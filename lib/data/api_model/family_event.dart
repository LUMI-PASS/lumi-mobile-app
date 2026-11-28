class FamilyEvent {
  const FamilyEvent({
    required this.id,
    required this.title,
    required this.summary,
    required this.imageUrl,
    required this.expiresAt,
    required this.dates,
    required this.venue,
    required this.address,
    required this.priceMin,
    required this.isFree,
    required this.ageMin,
    required this.ageMax,
    required this.bookingUrl,
    required this.sourceUrl,
    required this.bookingPhone,
    this.languages = const [],
  });

  final String id;
  final String title;
  final String summary;
  final String imageUrl;
  final DateTime expiresAt;
  final List<({DateTime date, String? time})> dates;
  final String? venue;
  final String? address;
  final int? priceMin;
  final bool isFree;
  final int? ageMin;
  final int? ageMax;
  final Uri? bookingUrl;
  final Uri? sourceUrl;
  final String? bookingPhone;

  /// Languages the event is held in (`uz`, `ru`, `en`) — not the language of
  /// this text. Empty when the organiser did not say.
  final List<String> languages;

  static FamilyEvent? tryFromJson(Object? data) {
    if (data is! Map) return null;
    final id = data['id'];
    final title = data['title'];
    final summary = data['summary'];
    final image = data['image_url'];
    final visibleUntil = data['visible_until'];
    if (id is! String ||
        title is! String ||
        title.trim().isEmpty ||
        summary is! String ||
        image is! String ||
        !image.startsWith('/uploads/') ||
        visibleUntil is! String) {
      return null;
    }
    final until = DateTime.tryParse('${visibleUntil}T00:00:00+05:00');
    if (until == null) return null;
    final dates = <({DateTime date, String? time})>[];
    final rawDates = data['dates'];
    if (rawDates is List) {
      for (final entry in rawDates) {
        if (entry is! Map || entry['date'] is! String) continue;
        final date = DateTime.tryParse(entry['date'] as String);
        if (date != null) dates.add((date: date, time: _text(entry['time'])));
      }
    }
    return FamilyEvent(
      id: id,
      title: title,
      summary: summary,
      imageUrl: image,
      expiresAt: until.add(const Duration(days: 1)),
      dates: dates,
      venue: _text(data['venue']),
      address: _text(data['address']),
      priceMin: _integer(data['price_min']),
      isFree: data['is_free'] == true,
      ageMin: _integer(data['age_min']),
      ageMax: _integer(data['age_max']),
      bookingUrl: _webLink(data['booking_url']),
      sourceUrl: _webLink(data['source_url']),
      bookingPhone: _text(data['booking_phone']),
      languages: [
        for (final l in (data['event_languages'] is List
            ? data['event_languages'] as List
            : const []))
          if (l is String && const {'uz', 'ru', 'en'}.contains(l)) l,
      ],
    );
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static int? _integer(Object? value) =>
      value is int && value >= 0 ? value : null;

  static Uri? _webLink(Object? value) {
    if (value is! String) return null;
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasAuthority || uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri.isScheme('https') || uri.isScheme('http') ? uri : null;
  }
}
