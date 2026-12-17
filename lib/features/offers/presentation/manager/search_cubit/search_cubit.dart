/// SearchCubit — search offers and count sponsorship views via use cases.

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:fixgo/core/constants/service_categories.dart';
import 'package:fixgo/core/helper/search_helper.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/features/offers/domain/use_cases/count_offer_view_use_case.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/entities/offer_entity.dart';
import '../../../domain/use_cases/search_offers_use_case.dart';
import 'search_state.dart';

List<OfferEntity> _sortSponsoredWithShuffle(List<OfferEntity> list) {
  final sponsored = list
      .where((e) => e.sp == true || e.isViewSponsored == true)
      .toList();

  final normal = list
      .where((e) => !(e.sp == true || e.isViewSponsored == true))
      .toList();

  /// 🔥 shuffle الإعلانات فقط
  sponsored.shuffle();

  /// ترتيب العادي حسب rating
  normal.sort((a, b) => b.averageRating.compareTo(a.averageRating));

  return [...sponsored, ...normal];
}

@injectable
class SearchCubit extends Cubit<SearchState> {
  final SearchOffersUseCase searchOffersUseCase;
  final CountOfferViewUseCase countOfferViewUseCase;
  final AppSessionCubit appSessionCubit;

  String _getUserHistoryKey() {
    final userId = appSessionCubit.currentUser?.uid ?? 'guest';
    return "search_history_$userId";
  }

  /// منع العد المتكرر لنفس الإعلان
  final Set<String> _countedOffersInThisSearch = {};

  SearchCubit(
    this.searchOffersUseCase,
    this.countOfferViewUseCase,
    this.appSessionCubit,
  ) : super(const SearchState());

  /// ===============================
  /// SEARCH
  /// ===============================
  List<OfferEntity> _sortSponsoredFirst(List<OfferEntity> list) {
    list.sort((a, b) {
      final aSponsored = a.sp == true || a.isViewSponsored == true;
      final bSponsored = b.sp == true || b.isViewSponsored == true;

      if (aSponsored && !bSponsored) return -1;
      if (!aSponsored && bSponsored) return 1;

      return b.averageRating.compareTo(a.averageRating);
    });

    return list;
  }

  Future<void> search(String query) async {
    final cleanedQuery = SearchHelper.normalizeArabic(query);

    if (cleanedQuery.isEmpty) {
      return;
    }

    emit(state.copyWith(isLoading: true, query: cleanedQuery, error: null));

    try {
      await saveSearchHistory(cleanedQuery);

      final result = await searchOffersUseCase(cleanedQuery);

      /// =========================
      /// FILTER
      /// =========================

      final filtered = result.where((offer) {
        final text = SearchHelper.normalizeArabic(
          "${offer.title} "
                  "${offer.profession} "
              "${ServiceCategories.searchNamesFor(offer.serviceCategory)} "
              "${ServiceCategories.searchNamesFor(offer.category, isCategory: true)} "
                  "${offer.description} "
                  "${offer.location}"
              .toLowerCase(),
        );

        return SearchHelper.smartSearch(cleanedQuery, text);
      }).toList();

      /// =========================
      /// Sponsored ترتيب
      /// =========================

      final finalList = _sortSponsoredWithShuffle(_withDistance(filtered));

      /// =========================
      /// Count Views
      /// =========================

      for (final offer in finalList) {
        await countOfferViewUseCase(
          offerId: offer.id,
          offerOwnerId: offer.userId,
          userId: appSessionCubit.currentUser?.uid,
        );
      }

      final history = await getSearchHistory();

      // A filter or sort the user applied stays applied for a new search
      // (the filter button shows it is active, and it can be cleared).
      emit(
        state.copyWith(
          isLoading: false,

          results: _visibleResults(finalList, state),

          originalResults: finalList,

          searchHistory: history,

          error: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  /// ===============================
  /// Sponsored Logic
  /// ===============================

  List<OfferEntity> _applySponsoredLogic(List<OfferEntity> offers) {
    List<OfferEntity> results = List.from(offers);

    /// حذف الإعلانات المنتهية
    results = results.where((offer) {
      /// SP دائمًا ظاهر
      if (offer.sp == true) {
        return true;
      }

      /// View Sponsored صالح
      if (offer.isViewSponsored == true && offer.remainingViews > 0) {
        return true;
      }

      /// إعلان عادي
      if (!offer.isViewSponsored) {
        return true;
      }

      return false;
    }).toList();

    /// ترتيب الإعلانات أولاً
    results.sort((a, b) {
      final aSponsored = a.sp == true || a.isViewSponsored == true;

      final bSponsored = b.sp == true || b.isViewSponsored == true;

      if (aSponsored && !bSponsored) {
        return -1;
      }

      if (!aSponsored && bSponsored) {
        return 1;
      }

      /// بعد sponsored
      return b.averageRating.compareTo(a.averageRating);
    });

    return results;
  }

  /// ===============================
  /// SORT
  /// ===============================
  /// True once the user picked a sort; until then results keep the
  /// sponsored-first order from the search.
  bool _userSorted = false;

  bool get _distanceKnown {
    final user = appSessionCubit.currentUser;
    return user?.latitude != null && user?.longitude != null;
  }

  /// Search results come from Firestore without a distance (it stays 0),
  /// so the distance filter and sort had nothing to work with.
  List<OfferEntity> _withDistance(List<OfferEntity> offers) {
    final user = appSessionCubit.currentUser;
    if (user?.latitude == null || user?.longitude == null) return offers;
    return offers
        .map(
          (offer) => offer.copyWith(
            distance: Geolocator.distanceBetween(
              user!.latitude!,
              user.longitude!,
              offer.latitude,
              offer.longitude,
            ),
          ),
        )
        .toList();
  }

  /// What the list shows: the full results, filtered, then sorted. Always
  /// starts from the full results, so filter and sort never undo each other
  /// and clearing the filter brings every result back.
  List<OfferEntity> _visibleResults(
    List<OfferEntity> original,
    SearchState filterState,
  ) {
    final filtered = original
        .where(
          (offer) => filterState.matchesFilter(
            offer,
            distanceKnown: _distanceKnown,
          ),
        )
        .toList();
    return _userSorted ? filterState.sorted(filtered) : filtered;
  }

  void applySort(SortType type) {
    _userSorted = true;
    final next = state.copyWith(selectedSort: type);
    emit(next.copyWith(results: _visibleResults(state.originalResults, next)));
  }

  /// ===============================
  /// FILTER
  /// ===============================

  void applyFilter({
    required double minRating,
    required double maxRating,
    required int minExperience,
    required int maxExperience,
    required double minDistance,
    required double maxDistance,
  }) {
    final next = state.copyWith(
      minRating: minRating,
      maxRating: maxRating,
      minExperience: minExperience,
      maxExperience: maxExperience,
      minDistance: minDistance,
      maxDistance: maxDistance,
    );
    emit(next.copyWith(results: _visibleResults(state.originalResults, next)));
  }

  /// Removes the applied filter and shows every result again (the chosen
  /// sort stays).
  void resetFilter() {
    final next = state.withFilterCleared();
    emit(next.copyWith(results: _visibleResults(state.originalResults, next)));
  }

  /// ===============================
  /// HISTORY
  /// ===============================

  Future<void> saveSearchHistory(String query) async {
    final prefs = await SharedPreferences.getInstance();

    final key = _getUserHistoryKey();

    List<String> history = prefs.getStringList(key) ?? [];

    history.removeWhere(
      (item) => item.trim().toLowerCase() == query.trim().toLowerCase(),
    );

    history.insert(0, query);

    if (history.length > 10) {
      history = history.take(10).toList();
    }

    await prefs.setStringList(key, history);
  }

  Future<List<String>> getSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_getUserHistoryKey()) ?? [];
  }

  Future<void> removeHistoryItem(String item) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> history = prefs.getStringList(_getUserHistoryKey()) ?? [];

    history.remove(item);

    await prefs.setStringList(_getUserHistoryKey(), history);

    emit(state.copyWith(searchHistory: history));
  }

  Future<void> clearAllHistory() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_getUserHistoryKey());

    emit(state.copyWith(searchHistory: []));
  }

  Future<void> loadHistory() async {
    final history = await getSearchHistory();

    emit(state.copyWith(searchHistory: history));
  }
}
