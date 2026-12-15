import 'package:fixgo/core/components/custom_top_message.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class LocationService {
  static Future<Position?> getCurrentLocation(
    BuildContext context, {
    bool requestPermission = true,
    bool offerSettingsWhenBlocked = false,
  }) async {
    // It's unsafe to use a BuildContext after an await.
    // So we should get the localizations before any async gaps.
    final l10n = AppLocalizations.of(context);
    final enableGpsMessage = l10n.enableGps;
    final permissionDeniedMessage = l10n.locationPermissionDenied;
    final permissionDeniedForeverMessage = l10n.locationPermissionDeniedForever;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      if (context.mounted) {
        CustomTopMessage.show(
          context,
          message: enableGpsMessage,
          type: MessageType.warning,
        );
      }
      return null;
    }

    var permission = await Geolocator.checkPermission();

    // Not determined yet. On iOS this is reported as denied until the user answers.
    if (permission == LocationPermission.denied) {
      if (!requestPermission) return null;

      permission = await Geolocator.requestPermission();

      // The user just tapped Don't Allow. Leave that choice alone and do not
      // open the Settings app.
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (context.mounted) {
          _showMessage(context, permissionDeniedMessage);
        }
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!context.mounted) return null;

      // Only when the user is trying to use a feature that needs location,
      // and only if access was already off before this attempt.
      if (offerSettingsWhenBlocked) {
        await _offerSettings(context, permissionDeniedForeverMessage);
      }
      return null;
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  static Future<void> _offerSettings(BuildContext context, String message) async {
    final l10n = AppLocalizations.of(context);
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.openLocationSettings),
            ),
          ],
        );
      },
    );

    if (openSettings == true) {
      await Geolocator.openAppSettings();
    }
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  static Future<String?> getCurrentCity(BuildContext context) async {
    final position = await getCurrentLocation(
      context,
      requestPermission: false,
    );

    if (position == null) return null;

    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isEmpty) return null;

    final place = placemarks.first;

    print("locality: ${place.locality}");
    print("subLocality: ${place.subLocality}");
    print("subAdministrativeArea: ${place.subAdministrativeArea}");
    print("administrativeArea: ${place.administrativeArea}");

    return place.locality ?? place.administrativeArea;
  }
}
