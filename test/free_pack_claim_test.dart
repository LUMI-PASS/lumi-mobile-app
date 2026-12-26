import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_pass/presentation/app/new_coins/free_pack_claim.dart';

/// A free claim whose answer was lost must be asked about again under the same
/// id — a new id would buy a second pack.
void main() {
  DioException error([int? status]) {
    final options = RequestOptions(path: 'purchase');
    return DioException(
      requestOptions: options,
      response: status == null
          ? null
          : Response(requestOptions: options, statusCode: status),
    );
  }

  Future<(Object?, List<String>)> claim(String pack, List<Object> answers) async {
    final ids = <String>[];
    Object? result;
    try {
      result = await FreePackClaim.run<String>(
        packId: pack,
        code: 'free',
        delays: List.filled(3, Duration.zero),
        send: (id) async {
          final answer = answers[ids.length];
          ids.add(id);
          if (answer is String) return answer;
          throw answer;
        },
      );
    } on DioException catch (e) {
      result = e.response?.statusCode ?? 'network';
    }
    return (result, ids);
  }

  test('a lost answer is asked for again with the same id', () async {
    final (result, ids) = await claim('a', [error(502), error(), 'paid']);
    expect(result, 'paid');
    expect(ids, hasLength(3));
    expect(ids.toSet(), hasLength(1));
    expect(ids.first, matches(RegExp(r'^[A-Za-z0-9-]{8,64}$')));
  });

  test('giving up keeps the id for the next press', () async {
    final (result, ids) = await claim('b', List.filled(4, error(502)));
    expect(result, 502);
    expect(ids, hasLength(4));
    final (again, next) = await claim('b', ['paid']);
    expect(again, 'paid');
    expect(next.single, ids.first);
  });

  test('an answered claim is over: the next one gets its own id', () async {
    final (_, first) = await claim('c', ['paid']);
    final (_, second) = await claim('c', ['paid']);
    expect(second.single, isNot(first.single));
  });

  test('an answer the app could not read keeps the id, and is not retried',
      () async {
    final ids = <String>[];
    Future<String> send(String id) async {
      ids.add(id);
      if (ids.length == 1) throw const FormatException('not an order');
      return 'paid';
    }

    Future<String> press() => FreePackClaim.run<String>(
          packId: 'e',
          code: 'free',
          delays: [Duration.zero],
          send: send,
        );
    await expectLater(press(), throwsFormatException);
    expect(ids, hasLength(1));
    expect(await press(), 'paid');
    expect(ids.last, ids.first);
  });

  test('a refusal is not retried and ends the claim', () async {
    final (result, ids) = await claim('d', [error(400)]);
    expect(result, 400);
    expect(ids, hasLength(1));
    final (_, next) = await claim('d', ['paid']);
    expect(next.single, isNot(ids.single));
  });
}
