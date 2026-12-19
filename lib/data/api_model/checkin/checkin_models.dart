import 'package:lumi_pass/common/utils/multi_lang.dart';

/// A ticket's `attendance_status`. [none] when nobody has marked it yet;
/// [unknown] for a value this build does not know.
enum CheckinAttendance {
  attended('attended'),
  notAttended('not_attended'),
  none(''),
  unknown('');

  const CheckinAttendance(this.key);

  final String key;

  static CheckinAttendance fromKey(String? key) {
    if (key == null || key.isEmpty) return none;
    for (final v in values) {
      if (v != none && v != unknown && v.key == key) return v;
    }
    return unknown;
  }
}

/// Who marked it: the parent at the QR ([selfQr]) or the centre's staff
/// ([staff], which the backend sends as null).
enum CheckinAttendanceSource {
  selfQr('self_qr'),
  staff(''),
  unknown('');

  const CheckinAttendanceSource(this.key);

  final String key;

  static CheckinAttendanceSource fromKey(String? key) {
    if (key == null || key.isEmpty) return staff;
    for (final v in values) {
      if (v != staff && v != unknown && v.key == key) return v;
    }
    return unknown;
  }
}

/// `GET /api/checkin/branch/:id` — the branch behind a scanned QR and the
/// user's tickets there.
class CheckinBranchData {
  const CheckinBranchData({
    required this.today,
    required this.branch,
    required this.tickets,
  });

  /// The server's date in Tashkent (`YYYY-MM-DD`), which is what decides
  /// "today" — not the phone's clock.
  final String today;
  final CheckinBranch branch;
  final List<CheckinTicket> tickets;

  List<CheckinTicket> get todays =>
      tickets.where((t) => t.ticketDate == today).toList();
  List<CheckinTicket> get upcoming =>
      tickets.where((t) => t.ticketDate != today).toList();

  factory CheckinBranchData.fromJson(Map<String, dynamic> json) {
    return CheckinBranchData(
      today: json['today']?.toString() ?? '',
      branch: CheckinBranch.fromJson(
          (json['branch'] as Map?)?.cast<String, dynamic>() ?? const {}),
      tickets: [
        for (final t in (json['tickets'] as List? ?? const []))
          if (t is Map) CheckinTicket.fromJson(t.cast<String, dynamic>()),
      ],
    );
  }
}

class CheckinBranch {
  const CheckinBranch({
    required this.id,
    required this.title,
    this.landmark,
    this.address,
    this.image,
    this.partnerTitle,
    this.partnerLogo,
  });

  final String id;
  final String title;
  final String? landmark;
  final String? address;
  final String? image;
  final String? partnerTitle;
  final String? partnerLogo;

  factory CheckinBranch.fromJson(Map<String, dynamic> json) {
    final partner = (json['partner'] as Map?)?.cast<String, dynamic>();
    return CheckinBranch(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      landmark: _nonEmpty(json['landmark']),
      address: _text(json['address']),
      image: _nonEmpty(json['image']),
      partnerTitle: _text(partner?['title']),
      partnerLogo: _nonEmpty(partner?['logo']),
    );
  }
}

class CheckinTicket {
  const CheckinTicket({
    required this.id,
    required this.ticketNo,
    required this.ticketDate,
    this.startTime,
    this.endTime,
    required this.ageFrom,
    required this.ageTo,
    this.attendanceStatus,
    this.attendedAt,
    this.attendanceSource,
    required this.canCheckIn,
    required this.activityName,
    this.activityImage,
    this.subcourseName,
  });

  final String id;
  final String ticketNo;
  final String ticketDate;
  final String? startTime;
  final String? endTime;
  final int ageFrom;
  final int ageTo;

  /// Raw wire values; read them through [attendance] and [source].
  final String? attendanceStatus;
  final DateTime? attendedAt;
  final String? attendanceSource;
  final bool canCheckIn;
  final String activityName;
  final String? activityImage;
  final String? subcourseName;

  CheckinAttendance get attendance =>
      CheckinAttendance.fromKey(attendanceStatus);
  CheckinAttendanceSource get source =>
      CheckinAttendanceSource.fromKey(attendanceSource);

  String? get timeRange => (startTime != null && endTime != null)
      ? '$startTime – $endTime'
      : startTime;

  CheckinTicket markedAttended(DateTime at) => CheckinTicket(
        id: id,
        ticketNo: ticketNo,
        ticketDate: ticketDate,
        startTime: startTime,
        endTime: endTime,
        ageFrom: ageFrom,
        ageTo: ageTo,
        attendanceStatus: CheckinAttendance.attended.key,
        attendedAt: at,
        attendanceSource: CheckinAttendanceSource.selfQr.key,
        canCheckIn: false,
        activityName: activityName,
        activityImage: activityImage,
        subcourseName: subcourseName,
      );

  factory CheckinTicket.fromJson(Map<String, dynamic> json) {
    final activity = (json['activity'] as Map?)?.cast<String, dynamic>();
    return CheckinTicket(
      id: json['_id']?.toString() ?? '',
      ticketNo: json['ticket_no']?.toString() ?? '',
      ticketDate: json['ticket_date']?.toString() ?? '',
      startTime: _nonEmpty(json['start_time']),
      endTime: _nonEmpty(json['end_time']),
      ageFrom: (json['age_from'] as num?)?.toInt() ?? 0,
      ageTo: (json['age_to'] as num?)?.toInt() ?? 0,
      attendanceStatus: _nonEmpty(json['attendance_status']),
      attendedAt:
          DateTime.tryParse(json['attended_at']?.toString() ?? '')?.toLocal(),
      attendanceSource: _nonEmpty(json['attendance_source']),
      canCheckIn: json['can_check_in'] == true,
      activityName: _text(activity?['name']) ?? '',
      activityImage: _nonEmpty(activity?['image']),
      subcourseName: _text(json['subcourse_name']),
    );
  }
}

String? _nonEmpty(Object? v) {
  final s = v?.toString().trim();
  return (s == null || s.isEmpty) ? null : s;
}

/// A field that is either a plain string or a `{uz, ru, en}` map.
String? _text(Object? v) {
  if (v is Map) {
    final s = multiLang(v.cast<String, dynamic>());
    return s.isEmpty ? null : s;
  }
  return _nonEmpty(v);
}
