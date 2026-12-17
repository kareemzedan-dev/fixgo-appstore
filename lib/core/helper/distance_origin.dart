import 'package:geolocator/geolocator.dart';
import 'package:fixgo/features/auth/domain/entities/user_entity.dart';
import 'package:fixgo/features/offers/domain/entities/offer_entity.dart';

/// Where distances to offers are measured from.
///
/// Prefers this phone's live GPS position (only when location is already
/// allowed: it never asks), and falls back to the user's saved location.
/// The saved location is a pin picked once at registration, so on its own
/// it can be far from where the user actually is.
class DistanceOrigin {
  DistanceOrigin._();

  static Position? _livePosition;

  /// Missing coordinates are stored as 0,0: that is not a real location.
  static bool isValid(double? lat, double? lng) =>
      lat != null && lng != null && !(lat == 0 && lng == 0);

  static ({double lat, double lng})? resolve(UserEntity? user) {
    final live = _livePosition;
    if (live != null) return (lat: live.latitude, lng: live.longitude);
    if (user != null && isValid(user.latitude, user.longitude)) {
      return (lat: user.latitude!, lng: user.longitude!);
    }
    return null;
  }

  static bool isKnown(UserEntity? user) => resolve(user) != null;

  /// Sets each offer's distance (meters) from the origin. Offers without
  /// valid coordinates keep distance 0 (shown as their area, not "0 km").
  static List<OfferEntity> withDistance(
    List<OfferEntity> offers,
    UserEntity? user,
  ) {
    final origin = resolve(user);
    if (origin == null) return offers;
    return offers.map((offer) {
      if (!isValid(offer.latitude, offer.longitude)) {
        return offer.copyWith(distance: 0);
      }
      return offer.copyWith(
        distance: Geolocator.distanceBetween(
          origin.lat,
          origin.lng,
          offer.latitude,
          offer.longitude,
        ),
      );
    }).toList();
  }

  /// Reads the live position if location is on and already allowed.
  /// Returns true when the origin moved, so lists should be rebuilt.
  static Future<bool> refreshLive() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return false;
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return false;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      final previous = _livePosition;
      _livePosition = position;
      // Ignore jitter under 50 m.
      return previous == null ||
          Geolocator.distanceBetween(
                previous.latitude,
                previous.longitude,
                position.latitude,
                position.longitude,
              ) >
              50;
    } catch (_) {
      return false;
    }
  }
}
