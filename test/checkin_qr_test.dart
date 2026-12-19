import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_pass/presentation/app/checkin/qr_scanner_page.dart';

/// The printed poster encodes `https://mobile-api.lumipass.uz/share/checkin/<id>`;
/// the in-app scanner must read exactly that and refuse anything else.
void main() {
  const id = '65f0c0ffee0000000000abcd';

  test('reads the branch id from the poster link', () {
    expect(
      checkinBranchIdOf('https://mobile-api.lumipass.uz/share/checkin/$id'),
      id,
    );
    expect(checkinBranchIdOf('  lumi://checkin/$id  '), id);
  });

  test('refuses other Lumi links, foreign links and junk', () {
    expect(
      checkinBranchIdOf('https://mobile-api.lumipass.uz/share/class/$id'),
      isNull,
    );
    expect(checkinBranchIdOf('https://evil.example/share/checkin/$id'), isNull);
    expect(
      checkinBranchIdOf('https://mobile-api.lumipass.uz/share/checkin'),
      isNull,
    );
    expect(checkinBranchIdOf('WIFI:S:centre;T:WPA;P:secret;;'), isNull);
    expect(checkinBranchIdOf(''), isNull);
  });
}
