import 'package:fixgo/core/helper/check_subscription_exprid.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('checksubscriptionExpired', () {
    test('returns true when the end date is today, regardless of time', () {
      final now = DateTime.now();
      final endDate = DateTime(now.year, now.month, now.day, 23, 59);

      expect(checksubscriptionExpired(endDate), isTrue);
    });

    test('returns true when the end date is before today', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final endDate = DateTime(
        yesterday.year,
        yesterday.month,
        yesterday.day,
        23,
        59,
      );

      expect(checksubscriptionExpired(endDate), isTrue);
    });

    test('returns false when the end date is after today', () {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final endDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);

      expect(checksubscriptionExpired(endDate), isFalse);
    });

    test('returns null when there is no end date', () {
      expect(checksubscriptionExpired(null), isNull);
    });
  });
}
