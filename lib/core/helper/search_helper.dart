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

  /// Same rules as [ServiceCategories.normalize]: one normalizer everywhere.
  ///
  /// It used to collapse repeated letters with `replaceAll(.., r'\1')`, but
  /// Dart's replaceAll does not expand `\1`, so it wrote a literal "\1"
  /// ("كهربائي" -> "كهربا\1", "glass" -> "gla\1") and broke those words.
  static String normalizeArabic(String text) =>
      ServiceCategories.normalize(text);

  static const String _wordChars = r'a-z0-9\u0600-\u06ff';
  static final Map<String, RegExp> _phraseCache = {};

  /// Matches a phrase as whole word(s) in normalized text, allowing the
  /// Arabic prefixes ال / بال / وال / و / ب before it. So "ac" no longer
  /// matches inside "facade", but "الكهرباء" still matches "كهرباء".
  static RegExp _phraseRegex(String normalizedPhrase) {
    return _phraseCache.putIfAbsent(
      normalizedPhrase,
      () => RegExp(
        '(^|[^$_wordChars])(?:ال|بال|وال|و|ب)?'
        '${RegExp.escape(normalizedPhrase)}'
        '(\$|[^$_wordChars])',
      ),
    );
  }

  static bool containsPhrase(String text, String phrase) {
    final normalizedPhrase = normalizeArabic(phrase);
    if (normalizedPhrase.isEmpty) return false;
    return _phraseRegex(normalizedPhrase).hasMatch(normalizeArabic(text));
  }

  /// The profession whose keyword matches the query best: the longest
  /// matching keyword wins across all professions, so "نقل اثاث" is furniture
  /// moving, not carpentry (which also lists "اثاث").
  static ({String profession, String keyword})? _bestProfessionMatch(
    String query,
  ) {
    final normalizedQuery = normalizeArabic(query);
    ({String profession, String keyword})? best;

    for (final entry in professionKeywords.entries) {
      for (final keyword in entry.value) {
        final normalizedKeyword = normalizeArabic(keyword);
        if (normalizedKeyword.isEmpty) continue;
        if (best != null && normalizedKeyword.length <= best.keyword.length) {
          continue;
        }
        if (_phraseRegex(normalizedKeyword).hasMatch(normalizedQuery)) {
          best = (profession: entry.key, keyword: normalizedKeyword);
        }
      }
    }

    return best;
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
    return _bestProfessionMatch(query)?.profession;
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

      // Keywords and aliases are normalized like the query is, otherwise
      // "أجهزة" is stored but the user's "اجهزه" never matches it.
      final profession = detectProfession(value);
      if (profession != null) {
        for (final keyword in professionKeywords[profession]!) {
          tokens.addAll(_tokenize(normalizeArabic(keyword)));
        }
      }

      final service = ServiceCategories.canonicalService(value);
      final serviceAliases = ServiceCategories.aliases[service] ?? const [];
      for (final alias in serviceAliases) {
        tokens.addAll(_tokenize(normalizeArabic(alias)));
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
    return professionKeywords[profession]!.any((keyword) {
      final normalizedKeyword = normalizeArabic(keyword);
      return normalizedKeyword.isNotEmpty &&
          _phraseRegex(normalizedKeyword).hasMatch(normalizedText);
    });
  }

  static bool smartSearch(String query, String text) {
    final normalizedText = normalizeArabic(text);
    var normalizedQuery = normalizeArabic(query);

    final match = _bestProfessionMatch(normalizedQuery);
    if (match != null) {
      if (!matchesProfession(normalizedQuery, normalizedText)) {
        return false;
      }

      // Remove the profession words (and any ال/ب prefix) from the query;
      // what is left (e.g. a city) must still match the text.
      normalizedQuery = normalizedQuery.replaceFirst(
        _phraseRegex(match.keyword),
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
