import 'package:dio/dio.dart';
import 'package:lumi_pass/data/storage/install_id.dart';

/// Claiming a pack its promocode made free.
///
/// The coins exist the moment the server says so, but its answer can be lost
/// on the way back (a deploy, a dropped connection). Every claim therefore
/// carries an id, and the SAME id goes out again until an answer arrives: the
/// server replies with the first order instead of making a second one.
class FreePackClaim {
  FreePackClaim._();

  /// Waits before each further attempt — a backend swap lasts a few seconds.
  static const _retryDelays = [
    Duration(milliseconds: 1500),
    Duration(seconds: 3),
    Duration(seconds: 5),
  ];

  /// Claims still waiting for an answer. Static, so leaving the checkout and
  /// coming back asks about the same claim.
  static final Map<String, String> _open = {};

  /// Runs [send] with the claim's id until the server answers. A refusal ends
  /// the claim; an answer still lost after the last attempt, or one the app
  /// could not read, keeps the id, so pressing the button again asks about the
  /// same claim. [send] runs again after the buyer may have left the screen, so
  /// it must not read anything off it.
  static Future<T> run<T>({
    required String packId,
    required String code,
    required Future<T> Function(String requestId) send,
    List<Duration> delays = _retryDelays,
  }) async {
    final key = '$packId:${code.trim().toUpperCase()}';
    final id = _open.putIfAbsent(key, generateInstallId);
    for (var attempt = 0;; attempt++) {
      try {
        final result = await send(id);
        _open.remove(key);
        return result;
      } catch (e) {
        if (_refused(e)) _open.remove(key);
        if (!_answerLost(e) || attempt >= delays.length) rethrow;
        await Future<void>.delayed(delays[attempt]);
      }
    }
  }

  /// The server's own no: this claim made nothing, so it is over.
  static bool _refused(Object e) =>
      e is DioException && (e.response?.statusCode ?? 500) < 500;

  /// No answer from the server itself, so the claim may well have gone through.
  static bool _answerLost(Object e) =>
      e is DioException && (e.response?.statusCode ?? 500) >= 500;
}
