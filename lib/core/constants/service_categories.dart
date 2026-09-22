class ServiceCategories {
  static const Map<String, String> categoryIds = {
    "خدمات المقاولات": "construction",
    "خدمات التنظيف": "cleaning",
    "خدمات النقل والتوصيل": "transportation",
    "خدمات الحدائق والزراعة": "gardening",
  };

  static const Map<String, String> serviceIds = {
    "مكيفات": "air_conditioning",
    "نجارة": "carpentry",
    "دهانات": "painting",
    "سباكة": "plumbing",
    "كهرباء": "electrical",
    "حدادة": "metalwork",
    "تشطيب": "finishing",
    "أجهزة منزلية": "home_appliances",
    "غسالات": "washing_machines",
    "سيراميك": "ceramics",
    "جبس بورد": "drywall",
    "مطابخ": "kitchens",
    "باركيه": "parquet",
    "أعمال بناء": "construction",
    "ديكور": "decoration",
    "صيانة سخانات": "water_heater_maintenance",
    "ألوميتال": "aluminum_works",
    "عزل أسطح": "roof_insulation",
    "مكافحة حشرات": "pest_control",
    "تركيب كاميرات": "security_cameras",
    "حدائق وزراعة": "gardening",
    "منازل": "homes",
    "مكاتب": "offices",
    "سجاد": "carpets",
    "خزانات": "tanks",
    "واجهات زجاج": "glass_facades",
    "نقل عفش": "furniture_moving",
    "تحريك أثاث": "furniture_moving",
    "توصيل طلبات": "delivery",
  };

  static const Map<String, List<String>> aliases = {
    "خدمات المقاولات": [
      "خدمات المقاولات",
      "construction services",
      "contracting services",
    ],
    "خدمات التنظيف": [
      "خدمات التنظيف",
      "clean",
      "cleaning",
      "cleaning services",
      "cleaning service",
    ],
    "خدمات النقل والتوصيل": [
      "خدمات النقل والتوصيل",
      "transportation services",
      "delivery services",
      "moving services",
    ],
    "خدمات الحدائق والزراعة": [
      "خدمات الحدائق والزراعة",
      "gardening services",
      "landscaping services",
    ],
    "مكيفات": ["مكيفات", "air conditioning", "air conditioner", "hvac"],
    "نجارة": ["نجارة", "carpentry", "carpenter", "woodworking"],
    "دهانات": ["دهانات", "دهان", "paint", "painting", "painter"],
    "سباكة": ["سباكة", "سباك", "plumbing", "plumber"],
    "كهرباء": ["كهرباء", "كهربائي", "electricity", "electrical", "electrician"],
    "حدادة": ["حدادة", "حداد", "metalwork", "blacksmith", "welder"],
    "تشطيب": ["تشطيب", "finishing", "finish work"],
    "أجهزة منزلية": ["أجهزة منزلية", "home appliances", "appliances"],
    "غسالات": ["غسالات", "washing machines", "washing machine", "washer"],
    "سيراميك": ["سيراميك", "ceramic", "ceramics"],
    "جبس بورد": ["جبس بورد", "gypsum board", "drywall"],
    "مطابخ": ["مطابخ", "kitchens", "kitchen"],
    "باركيه": ["باركيه", "parquet", "flooring"],
    "أعمال بناء": ["أعمال بناء", "construction", "building"],
    "ديكور": ["ديكور", "decor", "decoration", "interior design"],
    "صيانة سخانات": [
      "صيانة سخانات",
      "water heater maintenance",
      "water heater repair",
    ],
    "ألوميتال": ["ألوميتال", "aluminum works", "aluminium works"],
    "عزل أسطح": ["عزل أسطح", "roof insulation", "roof waterproofing"],
    "مكافحة حشرات": ["مكافحة حشرات", "pest control", "pest removal"],
    "تركيب كاميرات": ["تركيب كاميرات", "security cameras", "cctv installation"],
    "حدائق وزراعة": ["حدائق وزراعة", "gardening", "garden landscaping"],
    "منازل": ["منازل", "homes", "houses", "house cleaning"],
    "مكاتب": ["مكاتب", "offices", "office cleaning"],
    "سجاد": ["سجاد", "carpets", "carpet cleaning"],
    "خزانات": ["خزانات", "tanks", "tank cleaning"],
    "واجهات زجاج": ["واجهات زجاج", "glass facades", "facade cleaning"],
    "نقل عفش": ["نقل عفش", "furniture moving", "furniture movers"],
    "تحريك أثاث": ["تحريك أثاث", "furniture moving", "furniture relocation"],
    "توصيل طلبات": ["توصيل طلبات", "delivery", "deliveries", "courier"],
  };

  /// التصنيف الرئيسي
  static const Map<String, List<String>> categories = {
    /// =========================
    /// خدمات المقاولات (دمج)
    /// =========================
    "خدمات المقاولات": [
      "مكيفات",
      "نجارة",
      "دهانات", // بدل  دهانات
      "سباكة",
      "كهرباء",
      "حدادة",
      "تشطيب",
      "أجهزة منزلية",
      "غسالات",
      "سيراميك",
      "جبس بورد",
      "مطابخ",
      "باركيه",
      "أعمال بناء",
      "ديكور",
      "صيانة سخانات",
      "ألوميتال",
      "عزل أسطح",
      "تركيب كاميرات",
    ],

    /// =========================
    /// التنظيف
    /// =========================
    "خدمات التنظيف": [
      "منازل",
      "مكاتب",
      "سجاد",
      "خزانات",
      "واجهات زجاج",
      "مكافحة حشرات",
    ],

    /// =========================
    /// الحدائق والزراعة
    /// =========================
    "خدمات الحدائق والزراعة": ["حدائق وزراعة"],

    /// =========================
    /// النقل والتوصيل
    /// =========================
    "خدمات النقل والتوصيل": ["نقل عفش", "تحريك أثاث", "توصيل طلبات"],
  };

  static List<String> get mainCategories => categories.keys.toList();

  static List<String> get mainCategoryIds =>
      categories.keys.map(categoryId).toList();

  static List<String> getServiceIdsByCategory(String category) {
    return getServicesByCategory(category).map(serviceId).toList();
  }

  static String labelFor(String value, {required bool arabic}) {
    final normalizedValue = _normalize(value);
    final categoryMatch = categoryIds.entries
        .where((entry) => _normalize(entry.value) == normalizedValue)
        .map((entry) => entry.key)
        .firstOrNull;

    final serviceMatch = serviceIds.entries
        .where((entry) => _normalize(entry.value) == normalizedValue)
        .map((entry) => entry.key)
        .firstOrNull;

    final canonical = categoryMatch ?? serviceMatch ?? canonicalCategory(value);

    if (arabic) return canonical;

    final aliasesForValue = aliases[canonical] ?? const [];
    final displayLabel = aliasesForValue.firstWhere(
      (alias) => RegExp(r'[a-zA-Z]').hasMatch(alias),
      orElse: () => canonical,
    );

    return _humanizeDisplayLabel(displayLabel);
  }

  static List<String> getServicesByCategory(String category) {
    return categories[canonicalCategory(category)] ?? [];
  }

  static String canonicalCategory(String value) {
    final normalizedValue = _normalize(value);

    final categoryFromId = categoryIds.entries
        .where((entry) => entry.value == normalizedValue)
        .map((entry) => entry.key)
        .firstOrNull;
    if (categoryFromId != null) return categoryFromId;

    for (final entry in aliases.entries) {
      if (entry.value.any((alias) => _normalize(alias) == normalizedValue)) {
        if (categories.containsKey(entry.key)) return entry.key;
      }
    }

    return value;
  }

  static String canonicalService(String value) {
    final normalizedValue = _normalize(value);

    final serviceFromId = serviceIds.entries
        .where((entry) => entry.value == normalizedValue)
        .map((entry) => entry.key)
        .firstOrNull;
    if (serviceFromId != null) return serviceFromId;

    for (final entry in aliases.entries) {
      if (entry.value.any((alias) => _normalize(alias) == normalizedValue)) {
        return entry.key;
      }
    }

    return value;
  }

  static String categoryId(String value) {
    return categoryIds[canonicalCategory(value)] ?? _slug(value);
  }

  static String serviceId(String value) {
    return serviceIds[canonicalService(value)] ?? _slug(value);
  }

  static bool matchesCategory(String query, String storedValue) {
    return canonicalCategory(query) == canonicalCategory(storedValue);
  }

  static bool matchesService(String query, String storedValue) {
    return canonicalService(query) == canonicalService(storedValue);
  }

  static String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }

  static String _humanizeDisplayLabel(String value) {
    if (value.isEmpty) return value;

    final normalized = value.trim().replaceAll('_', ' ');
    if (normalized.isEmpty) return normalized;

    return normalized[0].toUpperCase() + normalized.substring(1);
  }

  static String _slug(String value) {
    return _normalize(value).replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  }
}
