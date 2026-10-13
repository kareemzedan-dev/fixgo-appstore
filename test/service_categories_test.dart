import 'package:fixgo/core/constants/service_categories.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('service dropdown options', () {
    test('has unique values in every category', () {
      for (final category in ServiceCategories.mainCategories) {
        final services = ServiceCategories.getServicesByCategory(category);

        expect(services.toSet(), hasLength(services.length), reason: category);
      }
    });

    test('keeps moving services selectable with their existing service ID', () {
      final movingServices = ServiceCategories.getServicesByCategory(
        'خدمات النقل والتوصيل',
      );

      expect(movingServices, contains('نقل عفش'));
      expect(movingServices, contains('تحريك أثاث'));
      expect(ServiceCategories.serviceId('نقل عفش'), 'furniture_moving');
      expect(ServiceCategories.serviceId('تحريك أثاث'), 'furniture_moving');
    });
  });
}
