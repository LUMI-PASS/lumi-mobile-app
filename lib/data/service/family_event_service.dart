import 'package:dio/dio.dart';
import 'package:lumi_pass/data/api_model/family_event.dart';

Future<List<FamilyEvent>> fetchFamilyEvents(Dio dio, String language) async {
  final response = await dio.get<dynamic>(
    'family-events',
    queryParameters: {'lang': language},
  );
  final body = response.data;
  final rows = body is Map ? body['data'] : null;
  if (rows is! List) return const [];
  return rows.map(FamilyEvent.tryFromJson).whereType<FamilyEvent>().toList();
}
