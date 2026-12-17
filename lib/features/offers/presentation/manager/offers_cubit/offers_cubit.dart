import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:fixgo/core/helper/distance_origin.dart';
import 'package:fixgo/core/helper/search_helper.dart';
import 'package:fixgo/core/constants/service_categories.dart';
import 'package:fixgo/core/session/app_session_cubit.dart';
import 'package:fixgo/core/session/app_session_state.dart';
import 'package:fixgo/features/offers/domain/use_cases/get_following_users_data_use_case.dart';
import 'package:fixgo/features/offers/domain/use_cases/get_my_services_use_case.dart';
import 'package:fixgo/features/offers/presentation/manager/search_cubit/search_state.dart';

import '../../../domain/entities/offer_entity.dart';
import '../../../domain/use_cases/get_nearby_offers_use_case.dart';
import '../../../domain/use_cases/get_offers_use_case.dart';
import '../../../domain/use_cases/get_recommended_offers_use_case.dart';
import '../../../domain/use_cases/get_similar_offers_use_case.dart';

/// الجديد 👇
import '../../../domain/use_cases/toggle_follow_use_case.dart';
import '../../../domain/use_cases/get_following_users_use_case.dart';
import '../../../domain/use_cases/get_following_offers_use_case.dart';

import 'offers_state.dart';

@injectable
class OffersCubit extends Cubit<OffersState> {
  final GetOffersUseCase getOffersUseCase;
  final GetNearbyOffersUseCase getNearbyOffersUseCase;
  final GetRecommendedOffersUseCase getRecommendedOffersUseCase;
  final GetSimilarOffersUseCase getSimilarOffersUseCase;
  final GetMyServicesUseCase getMyServicesUseCase;

  /// الجديد 👇
  final ToggleFollowUseCase toggleFollowUseCase;
  final GetFollowingUsersDataUseCase getFollowingUsersDataUseCase;
  final GetFollowingUsersUseCase getFollowingUsersUseCase;
  final GetFollowingOffersUseCase getFollowingOffersUseCase;
  final AppSessionCubit appSessionCubit;

  OffersCubit(
    this.getOffersUseCase,
    this.getNearbyOffersUseCase,
    this.getRecommendedOffersUseCase,
    this.getSimilarOffersUseCase,

    /// الجديد
    this.toggleFollowUseCase,
    this.getFollowingUsersUseCase,
    this.getFollowingOffersUseCase,
    this.appSessionCubit,
    this.getMyServicesUseCase,
    this.getFollowingUsersDataUseCase,
  ) : super(const OffersState()) {
    _listenToSession();
  }
  List<OfferEntity> _originalFollowing = [];
  SearchState searchState = SearchState();

  /// ===================================
  /// INIT
  /// ===================================

  Future<void> init() async {
    emit(state.copyWith(isLoading: true, error: null));

    // The home sections only need the offers: show them as soon as they
    // are loaded instead of also waiting for the following data.
    await loadHomeOffers();
    emit(state.copyWith(isLoading: false));

    try {
      await Future.wait([getFollowingUsers(), getFollowingOffers()]);
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> getFollowingUsersData() async {
    try {
      final users = await getFollowingUsersDataUseCase();

      emit(state.copyWith(followingUsers: users));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> getMyServices() async {
    try {
      final result = await getMyServicesUseCase();

      emit(state.copyWith(myServices: result));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  /// ===================================
  /// HOME OFFERS
  /// ===================================

  /// Max offers per home section; "show all" opens the full list.
  static const int _homeSectionLimit = 10;

  /// Offers farther than this are not "nearby".
  static const double _nearbyRadiusMeters = 20000;

  /// Loads the home screen with ONE Firestore read.
  ///
  /// It used to read the whole offers collection three times (getOffers,
  /// then getNearbyOffers and getRecommendedOffers, which each called
  /// getOffers again), and "nearby" waited for a live GPS fix even though
  /// the distance shown came from the saved location anyway.
  Future<void> loadHomeOffers() async {
    try {
      _rawOffers = await getOffersUseCase();
      _buildHomeSections();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
    // Show the lists right away from the saved location, then measure again
    // from this phone's live position once it arrives.
    unawaited(_refreshLivePosition());
  }

  Future<void> _refreshLivePosition() async {
    final moved = await DistanceOrigin.refreshLive();
    if (!moved || isClosed) return;
    _buildHomeSections();
    if (_originalFollowing.isNotEmpty) {
      _originalFollowing = _withDistance(_originalFollowing);
      _emitFollowing();
    }
  }

  /// Offers as downloaded (without distance), so the sections can be
  /// rebuilt for a new user / location without reading Firestore again.
  List<OfferEntity>? _rawOffers;

  StreamSubscription<AppSessionState>? _sessionSubscription;
  String? _lastSessionKey;

  /// The home lists depend on who is logged in and where they are. The
  /// session usually finishes loading after the offers (and changes on
  /// login, logout or a new saved location), so rebuild when it changes.
  void _listenToSession() {
    _lastSessionKey = _sessionKey();
    _sessionSubscription = appSessionCubit.stream.listen((_) {
      final key = _sessionKey();
      if (key == _lastSessionKey) return;
      final userChanged =
          key.split('|').first != (_lastSessionKey ?? '').split('|').first;
      _lastSessionKey = key;

      if (_rawOffers != null) _buildHomeSections();
      if (userChanged) {
        getFollowingUsers();
        getFollowingOffers();
      }
    });
  }

  String _sessionKey() {
    final user = appSessionCubit.currentUser;
    return '${user?.uid}|${user?.latitude}|${user?.longitude}|${user?.city}';
  }

  @override
  Future<void> close() {
    _sessionSubscription?.cancel();
    return super.close();
  }

  void _buildHomeSections() {
    final rawOffers = _rawOffers;
    if (rawOffers == null) return;
    {
      final offers = _withDistance(rawOffers);
      final user = appSessionCubit.currentUser;
      final city = (user?.city ?? '').trim().toLowerCase();

      bool inUserCity(OfferEntity offer) =>
          city.isNotEmpty && offer.location.toLowerCase().contains(city);

      // Nearby: by distance from the saved location. Without one, offers in
      // the user's city (or all offers when no city is set either).
      final List<OfferEntity> nearby;
      if (_distanceKnown) {
        final byDistance =
            offers
                .where(
                  (offer) =>
                      DistanceOrigin.isValid(offer.latitude, offer.longitude),
                )
                .toList()
              ..sort((a, b) => a.distance.compareTo(b.distance));
        final inRadius = byDistance
            .where((offer) => offer.distance <= _nearbyRadiusMeters)
            .toList();
        // Nothing inside the radius: show the closest offers anyway rather
        // than an empty section.
        nearby = inRadius.isNotEmpty ? inRadius : byDistance;
      } else {
        final sameCity = offers.where(inUserCity).toList();
        nearby = city.isEmpty ? offers : sameCity;
      }

      // Recommended: best rated in the user's area: within the nearby radius
      // when the location is known (a 5.0 worker 20 km away in the next
      // city counts), else in the user's city, else everywhere.
      final sameCity = offers.where(inUserCity).toList();
      final area = _distanceKnown
          ? nearby
          : (sameCity.isNotEmpty ? sameCity : offers);
      final recommended = (area.isNotEmpty ? [...area] : [...offers])
        ..sort((a, b) => b.averageRating.compareTo(a.averageRating));

      bool notSponsored(OfferEntity offer) => offer.isSponsored != true;

      emit(
        state.copyWith(
          allOffers: offers,
          // "Original" lists feed "show all" (sponsored included).
          nearbyOffersOriginal: nearby,
          recommendedOffersOriginal: recommended,
          // Home sections: no ads, limited to a few cards.
          nearbyOffers: nearby
              .where(notSponsored)
              .take(_homeSectionLimit)
              .toList(),
          recommendedOffers: recommended
              .where(notSponsored)
              .take(_homeSectionLimit)
              .toList(),
          isHomeFilterActive: false,
        ),
      );
    }
  }

  /// Kept for existing callers; all three now do the single home load.
  Future<void> getOffers() => loadHomeOffers();
  Future<void> getNearbyOffers() => loadHomeOffers();
  Future<void> getRecommendedOffers() => loadHomeOffers();

  Future<void> getSimilarOffers({
    required String offerId,
    required String serviceCategory,
  }) async {
    try {
      emit(state.copyWith(isSimilarLoading: true));

      final result = await getSimilarOffersUseCase(
        offerId: offerId,
        serviceCategory: serviceCategory,
      );

      emit(state.copyWith(similarOffers: result, isSimilarLoading: false));
    } catch (e) {
      emit(state.copyWith(isSimilarLoading: false, error: e.toString()));
    }
  }

  /// ===================================
  /// FOLLOW SYSTEM
  /// ===================================

  Future<void> toggleFollow(String userId) async {
    await toggleFollowUseCase(userId);

    await getFollowingUsers();
    await getFollowingOffers();
  }

  Future<void> getFollowingUsers() async {
    try {
      final result = await getFollowingUsersUseCase();

      emit(state.copyWith(followingIds: result));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> getFollowingOffers() async {
    try {
      final result = await getFollowingOffersUseCase();

      _originalFollowing = _withDistance(result); // ✅ حفظ الأصل

      _emitFollowing();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  /// True once the user picked a sort for the following list.
  bool _followingSorted = false;

  bool get _distanceKnown =>
      DistanceOrigin.isKnown(appSessionCubit.currentUser);

  /// Following offers arrive without a distance (0), so the distance filter
  /// and sort had nothing to work with.
  List<OfferEntity> _withDistance(List<OfferEntity> offers) =>
      DistanceOrigin.withDistance(offers, appSessionCubit.currentUser);

  /// The following list as shown: all followed offers, filtered, then
  /// sorted. Filter and sort no longer undo each other.
  List<OfferEntity> _visibleFollowing() {
    final filtered = _originalFollowing
        .where(
          (offer) =>
              searchState.matchesFilter(offer, distanceKnown: _distanceKnown),
        )
        .toList();
    return _followingSorted ? searchState.sorted(filtered) : filtered;
  }

  void _emitFollowing() {
    emit(
      state.copyWith(
        followingOffers: _visibleFollowing(),
        isFollowingFilterActive: searchState.isFilterActive,
      ),
    );
  }

  void sortFollowing(SortType type) {
    _followingSorted = true;
    searchState = searchState.copyWith(selectedSort: type);
    _emitFollowing();
  }

  void filterFollowing({
    required double minRating,
    required double maxRating,
    required int minExperience,
    required int maxExperience,
    required double minDistance,
    required double maxDistance,
  }) {
    searchState = searchState.copyWith(
      minRating: minRating,
      maxRating: maxRating,
      minExperience: minExperience,
      maxExperience: maxExperience,
      minDistance: minDistance,
      maxDistance: maxDistance,
    );
    _emitFollowing();
  }

  /// Removes the following-list filter (the chosen sort stays).
  void resetFollowingFilter() {
    searchState = searchState.withFilterCleared();
    _emitFollowing();
  }

  /// ===================================
  /// APPLY FILTER
  /// ===================================

  void applyFilter({
    String? category,
    String? service,
    double? minRating,
    double? maxRating,
    int? minExperience,
    int? maxExperience,
    double? minDistance,
    double? maxDistance,
  }) {
    // Same range rules as the filter sheet: a slider left at its end means
    // "no limit".
    const defaults = SearchState();
    final ranges = defaults.copyWith(
      minRating: minRating,
      maxRating: maxRating,
      minExperience: minExperience,
      maxExperience: maxExperience,
      minDistance: minDistance,
      maxDistance: maxDistance,
    );
    final selectedCategory = category ?? '';
    final selectedService = service ?? '';
    final hasCategory = selectedCategory.isNotEmpty;
    final hasService = selectedService.isNotEmpty;

    bool matches(OfferEntity offer) {
      if (offer.isSponsored == true) return false; // home lists hide ads
      if (hasCategory &&
          !ServiceCategories.matchesCategory(
            selectedCategory,
            offer.category,
          )) {
        return false;
      }
      // By service ID only: matching by profession keyword let e.g. a
      // painting filter also show finishing offers.
      if (hasService &&
          !ServiceCategories.matchesService(
            selectedService,
            offer.serviceCategory,
          )) {
        return false;
      }
      return ranges.matchesFilter(offer, distanceKnown: _distanceKnown);
    }

    // Filter each home list from its own original, instead of putting the
    // same filtered "all offers" list into both sections.
    emit(
      state.copyWith(
        nearbyOffers: state.nearbyOffersOriginal.where(matches).toList(),
        recommendedOffers: state.recommendedOffersOriginal
            .where(matches)
            .toList(),
        isHomeFilterActive: hasCategory || hasService || ranges.isFilterActive,
      ),
    );
  }

  /// ===================================
  /// RESET FILTER
  /// ===================================

  /// Removes the home filter: both sections show their full lists again
  /// (still without sponsored offers, like after loading).
  void resetFilter() {
    bool notSponsored(OfferEntity offer) => offer.isSponsored != true;
    emit(
      state.copyWith(
        nearbyOffers: state.nearbyOffersOriginal.where(notSponsored).toList(),
        recommendedOffers: state.recommendedOffersOriginal
            .where(notSponsored)
            .toList(),
        isHomeFilterActive: false,
      ),
    );
  }

  void searchOffers(String query, {required bool isNear}) {
    final source = isNear
        ? state.nearbyOffersOriginal
        : state.recommendedOffersOriginal;

    /// 👇 تنظيف النص
    final cleanedQuery = query.trim().toLowerCase();

    /// 👇 لو فاضي رجع كل الداتا
    if (cleanedQuery.isEmpty) {
      if (isNear) {
        emit(state.copyWith(nearbyOffers: source));
      } else {
        emit(state.copyWith(recommendedOffers: source));
      }

      return;
    }

    final filtered = source.where((offer) {
      final text = [
        offer.userName,
        offer.profession,
        offer.title,
        ServiceCategories.searchNamesFor(offer.serviceCategory),
        offer.description,
        offer.location,
      ].whereType<String>().join(' ');

      return SearchHelper.smartSearch(cleanedQuery, text);
    }).toList();

    if (isNear) {
      emit(state.copyWith(nearbyOffers: filtered));
    } else {
      emit(state.copyWith(recommendedOffers: filtered));
    }
  }

  void resetSearch({required bool isNear}) {
    if (isNear) {
      emit(state.copyWith(nearbyOffers: state.nearbyOffersOriginal));
    } else {
      emit(state.copyWith(recommendedOffers: state.recommendedOffersOriginal));
    }
  }
}
