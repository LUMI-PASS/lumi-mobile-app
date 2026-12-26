import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:lumi_pass/common/base/base_cubit.dart';
import 'package:lumi_pass/common/gen/strings.dart';
import 'package:lumi_pass/data/service/analytics_service.dart';
import 'package:lumi_pass/di/injection.dart';
import 'package:lumi_pass/data/storage/storage.dart';
import 'package:lumi_pass/domain/repo/auth/auth_repository.dart';
import 'package:lumi_pass/presentation/auth/sign_in_session.dart';
import 'package:lumi_pass/presentation/auth/telegram/telegram_web_login.dart';
import 'package:injectable/injectable.dart';
import 'login_state.dart';

@injectable
class LoginCubit extends BaseCubit<LoginBuildable, LoginListenable> {
  LoginCubit(this._repo, this._storage) : super(const LoginBuildable());
  final AuthRepository _repo;
  final Storage _storage;
  final _analytics = getIt<AnalyticsService>();

  Future<void> login(String phoneOrEmail) {
    final phone = phoneOrEmail.replaceAll("-", "");
    return callable(
      future: _repo.sendOtp(phone),
      buildOnStart: () => buildable.copyWith(isLoading: true),
      invokeOnData: (code) =>
          LoginListenable(effect: LoginEffect.verify, code: code),
      buildOnData: (_) => buildable.copyWith(isSelected: true),
      onData: (_) => _analytics.logEvent(
        AnalyticsEvent.otpRequested,
        params: {'phone_number': phone},
      ),
      onErrorData: (error) {
        final status = (error as DioException);
        if (status.response?.statusCode == 500 ||
            status.response?.statusCode == 502) {
          display.error(Strings.serverErrorTryLater);
        } else if (status.type == DioExceptionType.connectionError ||
            status.type == DioExceptionType.connectionTimeout) {
          display.error(Strings.connectionError);
        }
        display.error(error);
      },
      buildOnError: (error) {
        final status = (error as DioException);
        if (status.type == DioExceptionType.badResponse &&
            status.response?.statusCode == 401) {
          return buildable.copyWith(
              errorPassword: Strings.invalidCredentials, errorPhone: null);
        } else {
          return buildable;
        }
      },
      buildOnDone: () => buildable.copyWith(isLoading: false),
    );
  }

  /// Asks the server which bot to log in with, then has the page show
  /// Telegram's login.
  Future<void> startTelegramLogin() async {
    if (buildable.telegramLoading) return;
    await callable(
      future: _repo.telegramClientId(),
      buildOnStart: () => buildable.copyWith(telegramLoading: true),
      invokeOnData: (clientId) => LoginListenable(
        effect: LoginEffect.telegram,
        telegramLogin: TelegramWebLogin(clientId),
      ),
      onErrorData: _showTelegramError,
      buildOnDone: () => buildable.copyWith(telegramLoading: false),
    );
  }

  /// [callback] is the address Telegram's page finished on.
  Future<void> finishTelegramLogin(TelegramWebLogin login, Uri callback) async {
    try {
      final code = login.readCallback(callback);
      // Declined in Telegram: nothing went wrong, nothing to say.
      if (code == null) return;

      build((b) => b.copyWith(telegramLoading: true));
      final result = await _repo.telegramLogin(code);
      await applySignedInSession(
        storage: _storage,
        result: result,
        phone: result.user?.phoneNumber ?? '',
      );
      // Still busy: the screen is about to be left.
      invoke(const LoginListenable(effect: LoginEffect.signedIn));
    } catch (e, s) {
      log.e(e.toString(), error: e, stackTrace: s);
      build((b) => b.copyWith(telegramLoading: false));
      _showTelegramError(e);
    }
  }

  void _showTelegramError(dynamic error) {
    final response = error is DioException ? error.response : null;
    // No answer at all: the usual "check your connection".
    if (error is DioException && response == null) {
      display.error(error);
      return;
    }
    final data = response?.data;
    final message = data is Map ? data['message'] : null;
    display.error(
      switch (message) {
        'TELEGRAM_PHONE_REQUIRED' => 'telegram_login_phone_required',
        'TELEGRAM_PHONE_NOT_UZBEK' => 'telegram_login_phone_not_uzbek',
        _ when response?.statusCode == 503 => 'telegram_login_unavailable',
        _ => 'telegram_login_failed',
      }
          .tr(),
    );
  }

  void changePhoneState(bool isMatched) {
    build((buildable) => buildable.copyWith(isSelected: isMatched));
  }
}
