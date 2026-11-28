import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_pass/data/api_model/family_event.dart';

void main() {
  const event = {
    'id': 'event-1',
    'title': 'Qo‘g‘irchoq tomoshasi',
    'summary': 'Bolalar uchun',
    'image_url': '/uploads/event.webp',
    'visible_until': '2026-12-31',
    'dates': [
      {'date': '2026-12-31', 'time': '14:30'},
    ],
    'booking_url': 'javascript:alert(1)',
    'source_url': 'https://example.com/event',
  };

  test('shows an event through the last day in Tashkent', () {
    final parsed = FamilyEvent.tryFromJson(event)!;
    expect(parsed.title, 'Qo‘g‘irchoq tomoshasi');
    expect(parsed.expiresAt.toUtc(), DateTime.utc(2026, 12, 31, 19));
    expect(parsed.dates.single.time, '14:30');
  });

  test('ignores unsafe links and incomplete records', () {
    final parsed = FamilyEvent.tryFromJson(event)!;
    expect(parsed.bookingUrl, isNull);
    expect(parsed.sourceUrl, Uri.parse('https://example.com/event'));
    expect(
      FamilyEvent.tryFromJson({...event, 'image_url': 'https://example.com/x'}),
      isNull,
    );
    expect(FamilyEvent.tryFromJson({...event, 'visible_until': null}), isNull);
  });

  test('keeps only known event languages', () {
    expect(FamilyEvent.tryFromJson(event)!.languages, isEmpty);
    final parsed = FamilyEvent.tryFromJson({
      ...event,
      'event_languages': ['uz', 'ru', 'xx', 3],
    })!;
    expect(parsed.languages, ['uz', 'ru']);
  });
}
