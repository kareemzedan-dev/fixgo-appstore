import 'package:geolocator/geolocator.dart';

double calculateDistance({
  required double userLat,
  required double userLng,
  required double offerLat,
  required double offerLng,
}) {
  return Geolocator.distanceBetween(
    userLat,
    userLng,
    offerLat,
    offerLng,
  );
}

/// Meters to a km value for display: 2 decimals under 1 km (0.35, 0.03)
/// so nearby offers don't all read "0.0", 1 decimal from 1 km up.
String formatKm(double meters) {
  final km = meters / 1000;
  return km < 1 ? km.toStringAsFixed(2) : km.toStringAsFixed(1);
}
