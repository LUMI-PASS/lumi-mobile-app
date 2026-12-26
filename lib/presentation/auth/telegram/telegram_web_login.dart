import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// What the server needs to finish a login made on Telegram's page.
typedef TelegramWebCode = ({
  String code,
  String codeVerifier,
  String redirectUri,
});

/// One attempt at Telegram's web login (authorization code + PKCE), shown by
/// `TelegramLoginSheet`.
///
/// The page opens the Telegram app for the confirmation, waits for it, then
/// goes to [redirectUri], which the sheet catches instead of loading. The
/// server swaps the code, because Telegram asks for the client secret on a
/// website redirect.
class TelegramWebLogin {
  TelegramWebLogin(this.clientId);

  /// The bot's numeric id. Comes from the server, so the bot can be changed
  /// without an app release.
  final String clientId;

  /// Registered in BotFather (Login Widget) and allowed by the server. The
  /// consent screen names this domain. No such page exists, or needs to.
  static const redirectUri = 'https://lumipass.uz/auth/telegram/callback';

  /// `phone` is what finds the account: a Lumi account is a phone number.
  /// `profile` carries the Telegram user id.
  static const _scopes = ['openid', 'profile', 'phone'];

  final String _verifier = _randomString(32);
  final String _state = _randomString(16);

  Uri get url {
    final params = {
      'client_id': clientId,
      'response_type': 'code',
      'redirect_uri': redirectUri,
      'scope': _scopes.join(' '),
      'state': _state,
      'code_challenge':
          _base64Url(sha256.convert(ascii.encode(_verifier)).bytes),
      'code_challenge_method': 'S256',
    };
    // Encoded by hand: Uri's own encoder writes spaces as "+".
    final query = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
    return Uri.parse('https://oauth.telegram.org/auth?$query');
  }

  static bool isCallback(Uri uri) {
    final redirect = Uri.parse(redirectUri);
    return uri.scheme == redirect.scheme &&
        uri.host == redirect.host &&
        uri.path == redirect.path;
  }

  /// Reads Telegram's answer. Null when the user declined.
  TelegramWebCode? readCallback(Uri callback) {
    final params = callback.queryParameters;
    if (params['state'] != _state) {
      throw const FormatException('Telegram login: state mismatch');
    }
    final error = params['error'];
    if (error == 'access_denied') return null;
    final code = params['code'];
    if (error != null || code == null || code.isEmpty) {
      throw FormatException(
        'Telegram login: ${params['error_description'] ?? error ?? 'no code'}',
      );
    }
    return (code: code, codeVerifier: _verifier, redirectUri: redirectUri);
  }

  static String _randomString(int bytes) {
    final random = Random.secure();
    return _base64Url(List.generate(bytes, (_) => random.nextInt(256)));
  }

  static String _base64Url(List<int> bytes) =>
      base64UrlEncode(bytes).replaceAll('=', '');
}
