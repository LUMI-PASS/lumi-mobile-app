import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Self check-in at a centre: the parent scans the branch's printed QR
/// (`/share/checkin/<branchId>`), sees their tickets there, and taps
/// "I'm here" on today's. The partner bot's ticket-number check still works
/// alongside this — the backend refuses to overwrite a staff mark.
@injectable
class CheckinApi {
  final Dio _dio;

  CheckinApi(this._dio);

  /// The branch and this user's tickets there: today's first, then upcoming.
  Future<Response> forBranch(String branchId) {
    return _dio.get('checkin/branch/$branchId');
  }

  /// Marks today's ticket attended. 400 when it is not for today or not for
  /// this branch, 409 when it is already marked.
  Future<Response> checkIn(String bookingId, String branchId) {
    return _dio.post('checkin/$bookingId', data: {'branch_id': branchId});
  }
}
