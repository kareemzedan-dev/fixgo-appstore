import 'package:fixgo/core/constants/service_categories.dart';
import 'package:fixgo/core/utils/assets_manager.dart';

/// The icon of each service, keyed by its Arabic name in
/// [ServiceCategories.categories]. The same pictures the services tab uses.
class ServiceImages {
  static const Map<String, String> _images = {
    "مكيفات": AssetsManager.service1,
    "دهانات": AssetsManager.service3,
    "سباكة": AssetsManager.service4,
    "كهرباء": AssetsManager.service5,
    "حدادة": AssetsManager.service6,
    "سيراميك": AssetsManager.service7,
    "مطابخ": AssetsManager.service8,
    "أجهزة منزلية": AssetsManager.service9,
    "غسالات": AssetsManager.service10,
    "صيانة سخانات": AssetsManager.service11,
    "ألوميتال": AssetsManager.service12,
    "عزل أسطح": AssetsManager.service13,
    "تركيب كاميرات": AssetsManager.service14,
    "تشطيب": AssetsManager.service15,
    "أعمال بناء": AssetsManager.service17,
    "ديكور": AssetsManager.service18,
    "منازل": AssetsManager.service19,
    "مكاتب": AssetsManager.service20,
    "سجاد": AssetsManager.service21,
    "خزانات": AssetsManager.service22,
    "واجهات زجاج": AssetsManager.service23,
    "مكافحة حشرات": AssetsManager.service24,
    "نقل أثاث": AssetsManager.service25,
    "تحريك أثاث": AssetsManager.service26,
    "توصيل طلبات": AssetsManager.service27,
    "حدائق وزراعة": AssetsManager.service28,
    "جبس بورد": AssetsManager.service29,
  };

  /// Image for a service name, ID or alias; a generic icon if unknown.
  static String of(String service) {
    return _images[ServiceCategories.canonicalService(service)] ??
        AssetsManager.service5;
  }
}
