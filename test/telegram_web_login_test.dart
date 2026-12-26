import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_pass/presentation/auth/telegram/telegram_web_login.dart';

/// The two ends of Telegram's web login that the app owns: the address it
/// opens, and what it accepts back.
void main() {
  late TelegramWebLogin login;
  setUp(() => login = TelegramWebLogin('7000000001'));

  Uri callback(Map<String, String> params) =>
      Uri.parse(TelegramWebLogin.redirectUri).replace(queryParameters: {
        'state': login.url.queryParameters['state']!,
        ...params,
      });

  test('opens Telegram\'s page for our bot, asking for the phone number', () {
    final url = login.url;
    expect(url.origin + url.path, 'https://oauth.telegram.org/auth');
    expect(url.queryParameters['client_id'], '7000000001');
    expect(url.queryParameters['scope'], 'openid profile phone');
    expect(url.queryParameters['redirect_uri'], TelegramWebLogin.redirectUri);
    expect(url.queryParameters['code_challenge_method'], 'S256');
    // Telegram reads a "+" literally.
    expect(url.query.contains('+'), isFalse);
  });

  test('the secret verifier stays out of the address', () {
    final code = login.readCallback(callback({'code': 'abc'}))!;
    expect(code.code, 'abc');
    expect(code.redirectUri, TelegramWebLogin.redirectUri);
    expect(login.url.toString().contains(code.codeVerifier), isFalse);
  });

  test('declining is not an error', () {
    expect(login.readCallback(callback({'error': 'access_denied'})), isNull);
  });

  test('refuses an answer to another login, and one without a code', () {
    expect(
      () => login.readCallback(callback({'code': 'abc', 'state': 'other'})),
      throwsFormatException,
    );
    expect(() => login.readCallback(callback({})), throwsFormatException);
    expect(
      () => login.readCallback(callback({'error': 'server_error'})),
      throwsFormatException,
    );
  });

  test('recognises only its own callback address', () {
    expect(TelegramWebLogin.isCallback(callback({'code': 'abc'})), isTrue);
    for (final other in [
      'https://oauth.telegram.org/auth',
      'https://lumipass.uz/',
      'https://evil.example/auth/telegram/callback',
      'http://lumipass.uz/auth/telegram/callback',
    ]) {
      expect(TelegramWebLogin.isCallback(Uri.parse(other)), isFalse);
    }
  });
}
