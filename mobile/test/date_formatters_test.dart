import 'package:devondeck_mobile/core/date_formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matches the Web French medium date and short time formats', () {
    expect(
      formatFrenchDate('2026-12-20T09:00:00', includeTime: true),
      '20 déc. 2026 à 09:00',
    );
    expect(formatFrenchDate('2026-12-20T09:00:00'), '20 déc. 2026');
  });

  test('preserves invalid date input', () {
    expect(formatFrenchDate('date inconnue'), 'date inconnue');
  });
}
