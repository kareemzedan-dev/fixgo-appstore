/// ===============================
/// SearchState
/// ===============================
library;

import '../../../domain/entities/offer_entity.dart';

enum SortType {
  rating,
  experience,
  distance,
}

class SearchState {
  /// Slider bounds of the filter sheet. A value left at its bound means
  /// "no limit": 30 years means 30 or more, 50 km means any distance.
  static const double ratingMin = 0;
  static const double ratingMax = 5;
  static const int experienceMin = 1;
  static const int experienceMax = 30;
  static const double distanceMin = 1;
  static const double distanceMax = 50;

  final bool isLoading;
  final List<OfferEntity> results;
  final List<OfferEntity> originalResults;
  final List<String> searchHistory;
  final String query;
  final String? error;

  /// sorting
  final SortType selectedSort;

  /// filtering
  final double minRating;
  final double maxRating;

  final int minExperience;
  final int maxExperience;

  final double minDistance;
  final double maxDistance;

  const SearchState({
    this.isLoading = false,
    this.results = const [],
    this.originalResults = const [],
    this.searchHistory = const [],
    this.query = "",
    this.error,

    this.selectedSort = SortType.rating,

    this.minRating = ratingMin,
    this.maxRating = ratingMax,

    this.minExperience = experienceMin,
    this.maxExperience = experienceMax,

    this.minDistance = distanceMin,
    this.maxDistance = distanceMax,
  });

  /// True when any filter value differs from its default.
  bool get isFilterActive =>
      minRating > ratingMin ||
      maxRating < ratingMax ||
      minExperience > experienceMin ||
      maxExperience < experienceMax ||
      minDistance > distanceMin ||
      maxDistance < distanceMax;

  /// Whether [offer] passes the current filter.
  ///
  /// [distanceKnown] is false when the user has no saved location: offers
  /// then have no real distance, so the distance filter is skipped instead
  /// of hiding every offer. `offer.distance` is in meters.
  bool matchesFilter(OfferEntity offer, {required bool distanceKnown}) {
    final rating = offer.averageRating;
    if (minRating > ratingMin && rating < minRating) return false;
    if (maxRating < ratingMax && rating > maxRating) return false;

    final years = offer.yearsOfExperience;
    if (minExperience > experienceMin && years < minExperience) return false;
    if (maxExperience < experienceMax && years > maxExperience) return false;

    if (distanceKnown) {
      final km = offer.distance / 1000;
      if (minDistance > distanceMin && km < minDistance) return false;
      if (maxDistance < distanceMax && km > maxDistance) return false;
    }

    return true;
  }

  /// Returns [offers] sorted by [selectedSort] (a new list).
  List<OfferEntity> sorted(List<OfferEntity> offers) {
    final list = List<OfferEntity>.from(offers);
    switch (selectedSort) {
      case SortType.rating:
        list.sort((a, b) => b.averageRating.compareTo(a.averageRating));
      case SortType.experience:
        list.sort((a, b) => b.yearsOfExperience.compareTo(a.yearsOfExperience));
      case SortType.distance:
        list.sort((a, b) => a.distance.compareTo(b.distance));
    }
    return list;
  }

  /// The same state with every filter value back to its default.
  SearchState withFilterCleared() {
    return copyWith(
      minRating: ratingMin,
      maxRating: ratingMax,
      minExperience: experienceMin,
      maxExperience: experienceMax,
      minDistance: distanceMin,
      maxDistance: distanceMax,
    );
  }

  SearchState copyWith({
    bool? isLoading,
    List<OfferEntity>? results,
    List<OfferEntity>? originalResults,
    List<String>? searchHistory,
    String? query,
    String? error,

    SortType? selectedSort,

    double? minRating,
    double? maxRating,

    int? minExperience,
    int? maxExperience,

    double? minDistance,
    double? maxDistance,
  }) {
    return SearchState(
      isLoading: isLoading ?? this.isLoading,
      results: results ?? this.results,
      originalResults:
          originalResults ?? this.originalResults,
      searchHistory:
          searchHistory ?? this.searchHistory,
      query: query ?? this.query,
      error: error,

      selectedSort:
          selectedSort ?? this.selectedSort,

      minRating: minRating ?? this.minRating,
      maxRating: maxRating ?? this.maxRating,

      minExperience:
          minExperience ?? this.minExperience,
      maxExperience:
          maxExperience ?? this.maxExperience,

      minDistance:
          minDistance ?? this.minDistance,
      maxDistance:
          maxDistance ?? this.maxDistance,
    );
  }
}
