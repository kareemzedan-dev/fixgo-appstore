class ServiceCategories {
  static const Map<String, String> categoryIds = {
    "خدمات المقاولات": "construction",
    "خدمات التنظيف": "cleaning",
    "خدمات النقل والتوصيل": "transportation",
    "خدمات الحدائق والزراعة": "gardening",
  };

  /// Every ID here must be unique, and must not equal any category ID.
  static const Map<String, String> serviceIds = {
    "مكيفات": "air_conditioning",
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
    "أعمال بناء": "building_works",
    "ديكور": "decoration",
    "صيانة سخانات": "water_heater_maintenance",
    "ألوميتال": "aluminum_works",
    "عزل أسطح": "roof_insulation",
    "مكافحة حشرات": "pest_control",
    "تركيب كاميرات": "security_cameras",
    "حدائق وزراعة": "garden_care",
    "منازل": "homes",
    "مكاتب": "offices",
    "سجاد": "carpets",
    "خزانات": "tanks",
    "واجهات زجاج": "glass_facades",
    "نقل أثاث": "furniture_moving",
    "تحريك أثاث": "furniture_relocation",
    "توصيل طلبات": "delivery",
  };

  /// Service IDs that older app versions wrote to Firestore and that were
  /// later renamed. Old documents still carry them, so they are read as the
  /// service they now belong to.
  static const Map<String, String> legacyServiceIds = {
    "construction": "أعمال بناء", // now building_works
    "gardening": "حدائق وزراعة", // now garden_care
  };

  /// Services removed from the app. They can no longer be chosen, but old
  /// offers and profiles may still hold them, so they keep a readable label.
  static const Map<String, String> retiredServiceIds = {
    "نجارة": "carpentry",
    "باركيه": "parquet",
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
    "دهانات": ["دهانات", "دهان", "painting", "paint", "painter"],
    "سباكة": ["سباكة", "سباك", "plumbing", "plumber"],
    "كهرباء": ["كهرباء", "كهربائي", "electricity", "electrical", "electrician"],
    "حدادة": ["حدادة", "حداد", "metalwork", "blacksmith", "welder"],
    "تشطيب": ["تشطيب", "finishing", "finish work"],
    "أجهزة منزلية": ["أجهزة منزلية", "home appliances", "appliances"],
    "غسالات": ["غسالات", "washing machines", "washing machine", "washer"],
    "سيراميك": ["سيراميك", "ceramic", "ceramics"],
    "جبس بورد": ["جبس بورد", "gypsum board", "drywall"],
    "مطابخ": ["مطابخ", "kitchens", "kitchen"],
    "أعمال بناء": ["أعمال بناء", "construction work", "building"],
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
    "نقل أثاث": [
      "نقل أثاث",
      "نقل عفش", // old name, still stored in existing profiles
      "furniture moving",
      "furniture movers",
    ],
    "تحريك أثاث": ["تحريك أثاث", "furniture relocation", "furniture shifting"],
    "توصيل طلبات": ["توصيل طلبات", "delivery", "deliveries", "courier"],

    // Retired services: kept only so old data still shows a proper label.
    "نجارة": ["نجارة", "carpentry", "carpenter", "woodworking"],
    "باركيه": ["باركيه", "parquet", "flooring"],
  };

  /// التصنيف الرئيسي
  static const Map<String, List<String>> categories = {
    /// =========================
    /// خدمات المقاولات (دمج)
    /// =========================
    "خدمات المقاولات": [
      "مكيفات",
      "دهانات",
      "سباكة",
      "كهرباء",
      "حدادة",
      "تشطيب",
      "أجهزة منزلية",
      "غسالات",
      "سيراميك",
      "جبس بورد",
      "مطابخ",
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
    "خدمات النقل والتوصيل": ["نقل أثاث", "تحريك أثاث", "توصيل طلبات"],
  };

  static List<String> get mainCategories => categories.keys.toList();

  /// Shown in "الأكثر رواجاً" when there are not enough offers to rank.
  static const List<String> defaultPopularServices = [
    "سباكة",
    "كهرباء",
    "مكيفات",
    "دهانات",
    "حدادة",
    "جبس بورد",
    "نقل أثاث",
    "مكافحة حشرات",
  ];

  /// Services ranked by how many offers use them, most خfirst, as Arabic
  /// service names. [storedServices] are the offers' stored service values
  /// (`serviceCategory`, IDs or old names). Only services the app still
  /// offers are counted; the list is topped up from
  /// [defaultPopularServices] so it always has [limit] items.
  static List<String> popularServices(
    Iterable<String> storedServices, {
    int limit = 8,
  }) {
    final available = categories.values.expand((services) => services).toSet();
    final counts = <String, int>{};
    for (final value in storedServices) {
      final service = canonicalService(value);
      if (available.contains(service)) {
        counts[service] = (counts[service] ?? 0) + 1;
      }
    }

    int defaultRank(String service) {
      final index = defaultPopularServices.indexOf(service);
      return index == -1 ? defaultPopularServices.length : index;
    }

    final ranked = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0
            ? byCount
            : defaultRank(a).compareTo(defaultRank(b));
      });

    return {...ranked, ...defaultPopularServices}.take(limit).toList();
  }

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

    return _displayLabel(
      categoryMatch ?? _canonicalLabelKey(value),
      arabic: arabic,
    );
  }

  /// Label for a value known to be a service, such as an offer's
  /// `serviceId`. Unlike [labelFor] it never reads the value as a category,
  /// so old offers whose serviceId is "construction" or "gardening" show the
  /// service name, not the category name.
  static String serviceLabelFor(String value, {required bool arabic}) {
    return _displayLabel(canonicalService(value), arabic: arabic);
  }

  /// The Arabic name and all aliases of a stored value, joined for local
  /// text search. Offers store IDs ("plumbing"), so without this a search
  /// for "سباكة" would not match an offer whose title doesn't contain it.
  static String searchNamesFor(String value, {bool isCategory = false}) {
    if (value.trim().isEmpty) return '';
    final key = isCategory ? canonicalCategory(value) : canonicalService(value);
    return [
      value,
      ...(aliases[key] ?? [key]),
    ].join(' ');
  }

  static String _displayLabel(String canonical, {required bool arabic}) {
    if (arabic) return canonical;

    final aliasesForValue = aliases[canonical] ?? const [];
    final displayLabel = aliasesForValue.firstWhere(
      (alias) => RegExp(r'[a-zA-Z]').hasMatch(alias),
      orElse: () => canonical,
    );

    return _humanizeDisplayLabel(displayLabel);
  }

  static String _canonicalLabelKey(String value) {
    final category = canonicalCategory(value);
    if (categories.containsKey(category)) return category;
    return canonicalService(value);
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

    final serviceFromId =
        serviceIds.entries
            .where((entry) => entry.value == normalizedValue)
            .map((entry) => entry.key)
            .firstOrNull ??
        legacyServiceIds[normalizedValue] ??
        retiredServiceIds.entries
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
    final canonical = canonicalService(value);
    return serviceIds[canonical] ??
        retiredServiceIds[canonical] ??
        _slug(value);
  }

  /// The current ID of a service plus any old IDs that existing Firestore
  /// documents may still hold for it. Use it in `whereIn` queries.
  static List<String> serviceIdsForQuery(String value) {
    final canonical = canonicalService(value);
    final ids = {
      serviceId(value),
      for (final entry in legacyServiceIds.entries)
        if (entry.value == canonical) entry.key,
    }.where((id) => id.isNotEmpty).toList();
    // Firestore rejects an empty whereIn list.
    return ids.isEmpty ? [value] : ids;
  }

  static bool matchesCategory(String query, String storedValue) {
    return canonicalCategory(query) == canonicalCategory(storedValue);
  }

  static bool matchesService(String query, String storedValue) {
    return canonicalService(query) == canonicalService(storedValue);
  }

  /// The one text normalizer for services and search. SearchHelper uses it
  /// too, so names, stored search tokens and typed queries always match.
  static String normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        // Diacritics and tatweel.
        .replaceAll(RegExp(r'[ً-ْـ]'), '');
  }

  static String _normalize(String value) => normalize(value);

  static String _humanizeDisplayLabel(String value) {
    if (value.isEmpty) return value;

    final normalized = value.trim().replaceAll('_', ' ');
    if (normalized.isEmpty) return normalized;

    return normalized[0].toUpperCase() + normalized.substring(1);
  }

  /// Fallback ID for a value not in the lists. Arabic letters are kept, so
  /// two different unknown Arabic values never collapse into the same ID.
  static String _slug(String value) {
    return _normalize(value)
        .replaceAll(RegExp(r'[^a-z0-9؀-ۿ]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }
}
