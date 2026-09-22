import 'package:fixgo/core/constants/cities.dart';
import 'package:fixgo/core/constants/profession_keywords.dart';
import 'package:fixgo/core/constants/service_categories.dart';

/// ===============================
/// data/helpers/search_helper.dart
/// ===============================

class SearchHelper {
  static const List<String> ignoredWords = [
    "معلم",
    "ممتاز",
    "خبير",
    "محترف",
    "شاطر",
    "في",
    "ب",
    "بـ",
    "من",
    "الى",
    "عن",
    "على",
  ];

  static String normalizeArabic(String text) {
    text = text.toLowerCase();

    /// توحيد الهمزات
    text = text.replaceAll(RegExp(r'[أإآ]'), 'ا');

    /// تحويل ة → ه
    text = text.replaceAll('ة', 'ه');

    /// حذف التشكيل
    text = text.replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '');

    text = text.replaceAll('ى', 'ي').replaceAll('ؤ', 'و').replaceAll('ئ', 'ي');

    /// حذف تكرار الحروف
    text = text.replaceAll(RegExp(r'(.)\1+'), r'\1');

    return text;
  }

  static String? detectCity(String query) {
    final normalizedQuery = normalizeArabic(query);

    for (final city in cities) {
      if (normalizedQuery.contains(normalizeArabic(city))) {
        return city;
      }
    }

    return null;
  }

  static String? detectProfession(String query) {
    final normalizedQuery = normalizeArabic(query);

    for (final entry in professionKeywords.entries) {
      final keywords = [...entry.value]
        ..sort(
          (a, b) =>
              normalizeArabic(b).length.compareTo(normalizeArabic(a).length),
        );

      for (final keyword in keywords) {
        if (normalizedQuery.contains(normalizeArabic(keyword))) {
          return entry.key;
        }
      }
    }

    return null;
  }

  static String? professionId(String value) {
    final profession = detectProfession(value);
    if (profession == null) return null;

    const ids = {
      "سباك": "plumber",
      "كهربائي": "electrician",
      "نجار": "carpenter",
      "نقاش": "painter",
      "مقاول": "contractor",
      "مكيفات": "air_conditioning",
      "حداد": "metal_worker",
      "بلاط": "tiler",
      "تنظيف": "cleaner",
      "نقل عفش": "furniture_mover",
      "المنيوم": "aluminum_worker",
      "زجاج": "glazier",
      "دهان سيارات": "car_painter",
      "تبريد وتدفئة": "heating_refrigeration",
      "عزل": "insulation",
    };

    return ids[profession];
  }

  static List<String> buildSearchTokens(Iterable<String?> values) {
    final tokens = <String>{};

    void addText(String? value) {
      if (value == null || value.trim().isEmpty) return;

      tokens.addAll(_tokenize(normalizeArabic(value)));

      final profession = detectProfession(value);
      if (profession != null) {
        for (final keyword in professionKeywords[profession]!) {
          tokens.addAll(_tokenize(keyword));
        }
      }

      final service = ServiceCategories.canonicalService(value);
      final serviceAliases = ServiceCategories.aliases[service] ?? const [];
      for (final alias in serviceAliases) {
        tokens.addAll(_tokenize(alias));
      }
    }

    for (final value in values) {
      addText(value);
    }

    return tokens.where((token) => token.length > 1).toList();
  }

  static List<String> searchTokensForQuery(String query) {
    return _tokenize(normalizeArabic(query))
        .where((token) => token.length > 1 && !ignoredWords.contains(token))
        .toSet()
        .toList();
  }

  static List<String> _tokenize(String value) {
    return value
        .split(RegExp(r'[^a-z0-9\u0600-\u06ff]+'))
        .where((token) => token.isNotEmpty)
        .toList();
  }

  static bool matchesProfession(String query, String text) {
    final profession = detectProfession(query);
    if (profession == null) return false;

    final normalizedText = normalizeArabic(text);
    return professionKeywords[profession]!.any(
      (keyword) => normalizedText.contains(normalizeArabic(keyword)),
    );
  }

  static bool smartSearch(String query, String text) {
    final normalizedText = normalizeArabic(text);
    var normalizedQuery = normalizeArabic(query);

    final profession = detectProfession(normalizedQuery);
    if (profession != null) {
      final keywords = [...professionKeywords[profession]!]
        ..sort(
          (a, b) =>
              normalizeArabic(b).length.compareTo(normalizeArabic(a).length),
        );
      final matchingKeyword = keywords.firstWhere(
        (keyword) => normalizedQuery.contains(normalizeArabic(keyword)),
        orElse: () => profession,
      );

      if (!matchesProfession(normalizedQuery, normalizedText)) {
        return false;
      }

      normalizedQuery = normalizedQuery.replaceFirst(
        normalizeArabic(matchingKeyword),
        ' ',
      );

      if (normalizedQuery.trim().isEmpty) {
        return true;
      }
    }

    final words = normalizedQuery
        .split(" ")
        .map((word) {
          var w = normalizeArabic(word);

          /// إزالة البادئات
          if (w.startsWith("ب") && w.length > 2) {
            w = w.substring(1);
          }

          if (w.startsWith("ال") && w.length > 3) {
            w = w.substring(2);
          }

          return w;
        })
        .where(
          (w) => w.isNotEmpty && !ignoredWords.contains(normalizeArabic(w)),
        )
        .toList();

    if (words.isEmpty) {
      return false;
    }

    int matchedWords = 0;

    for (final word in words) {
      if (normalizedText.contains(normalizeArabic(word))) {
        matchedWords++;
      }
    }

    /// =========================
    /// لو كلمة واحدة فقط
    /// =========================

    if (words.length == 1) {
      return matchedWords == 1;
    }

    /// =========================
    /// لو كلمتين أو أكثر
    /// لازم كلهم يتطابقوا
    /// =========================

    return matchedWords == words.length;
  }
}
