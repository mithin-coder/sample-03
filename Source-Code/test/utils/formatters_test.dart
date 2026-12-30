import 'package:flutter_test/flutter_test.dart';
import 'package:safedeaf_alert/utils/formatters.dart';

void main() {
  group('formatters', () {
    test('formatAlertTimestamp formats date and 12-hour time', () {
      expect(
        formatAlertTimestamp(DateTime(2026, 12, 30, 17, 5)),
        '30/12/2026  •  5:05 PM',
      );
      expect(
        formatAlertTimestamp(DateTime(2026, 1, 5, 0, 30)),
        '05/01/2026  •  12:30 AM',
      );
    });

    test('formatPercent clamps and rounds normalized values', () {
      expect(formatPercent(0.65), '65%');
      expect(formatPercent(-0.2), '0%');
      expect(formatPercent(1.5), '100%');
    });

    test('formatFrequencyHz handles zero and positive values', () {
      expect(formatFrequencyHz(0), '-- Hz');
      expect(formatFrequencyHz(2140.4), '2140 Hz');
    });
  });
}
