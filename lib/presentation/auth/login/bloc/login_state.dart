import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lumi_pass/presentation/auth/telegram/telegram_web_login.dart';

part 'login_state.freezed.dart';

@freezed
class LoginBuildable with _$LoginBuildable {
  const factory LoginBuildable({
    @Default(false) bool isSelected,
    @Default(false) bool isLoading,

    /// Opening Telegram's page, or finishing the login it returned.
    @Default(false) bool telegramLoading,
    @Default(false) bool success,
    @Default(null) String? errorPhone,
    @Default(null) String? errorPassword,
  }) = _LoginBuildable;
}

@freezed
class LoginListenable with _$LoginListenable {
  const factory LoginListenable({
    required LoginEffect effect,
    @Default(null) int? code,

    /// The attempt to show, with [LoginEffect.telegram].
    @Default(null) TelegramWebLogin? telegramLogin,
  }) = _LoginListenable;
}

enum LoginEffect {
  verify,
  reg,

  /// Show Telegram's login page.
  telegram,

  /// Signed in through Telegram: enter the app.
  signedIn,
}
