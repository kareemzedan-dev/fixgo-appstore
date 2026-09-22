import 'package:fixgo/core/constants/service_categories.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ServiceCategories.labelFor', () {
    test('returns a readable English label instead of the raw ID', () {
      expect(
        ServiceCategories.labelFor('air_conditioning', arabic: false),
        'Air conditioning',
      );

      expect(
        ServiceCategories.labelFor('construction', arabic: false),
        'Construction services',
      );
    });

    test('keeps Arabic labels in Arabic', () {
      expect(
        ServiceCategories.labelFor('مكيفات', arabic: true),
        'مكيفات',
      );
    });
  });
}
