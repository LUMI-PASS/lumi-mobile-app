import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:lumi_pass/presentation/auth/telegram/telegram_web_login.dart';

@injectable
class AuthApi {
  final Dio _dio;

  AuthApi(this._dio);

  Future<Response> sendOtp(String phone) {
    return _dio.post('auth/send-otp', data: {'phone': phone.trim()});
  }

  Future<Response> verifyOtp(String phone, String code) {
    return _dio.post('auth/verify-otp', data: {
      'phone': phone.trim(),
      'code': code,
    });
  }

  Future<Response> register({
    required String phone,
    required String firstName,
    required String lastName,
  }) {
    return _dio.post('auth/register', data: {
      'phone': phone.trim(),
      'first_name': firstName,
      'last_name': lastName,
    });
  }

  /// The bot id Telegram's login page is opened with.
  Future<Response> telegramLoginConfig() {
    return _dio.get('auth/telegram/config');
  }

  /// Finishes a login made on Telegram's page. No phone number — Telegram
  /// vouches for it.
  Future<Response> telegramLogin(TelegramWebCode result) {
    return _dio.post('auth/telegram/code', data: {
      'code': result.code,
      'code_verifier': result.codeVerifier,
      'redirect_uri': result.redirectUri,
    });
  }
}
