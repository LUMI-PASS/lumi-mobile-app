import 'package:lumi_pass/data/api_model/profile_model/profile_model.dart';
import 'package:lumi_pass/presentation/auth/telegram/telegram_web_login.dart';

class VerifyOtpResult {
  final bool isNewUser;
  final String? accessToken;
  final ProfileModel? user;

  VerifyOtpResult({
    required this.isNewUser,
    this.accessToken,
    this.user,
  });
}

abstract class AuthRepository {
  Future<int?> sendOtp(String phone);

  Future<VerifyOtpResult> verifyOtp(String phone, String code);

  /// The bot id Telegram's login page is opened with. The server's answer, so
  /// the bot can be changed without an app release.
  Future<String> telegramClientId();

  /// Signs in with what Telegram's login page returned.
  Future<VerifyOtpResult> telegramLogin(TelegramWebCode result);

  Future<ProfileModel> register({
    required String phone,
    required String firstName,
    required String lastName,
  });

  Future<void> logout();
}
