import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lottie/lottie.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/assets_manager.dart';
import 'package:fixgo/l10n/app_localizations.dart';

class LocationPermissionView extends StatefulWidget {
  final String type;

  const LocationPermissionView({super.key, required this.type});

  @override
  State<LocationPermissionView> createState() => _LocationPermissionViewState();
}

class _LocationPermissionViewState extends State<LocationPermissionView> {
  bool _isCheckingPermission = false;
  bool _showRecoveryOptions = false;
  bool _isPermissionPermanentlyDenied = false;
  bool _isLocationServiceDisabled = false;

  bool get isWorker => widget.type == "worker" || widget.type == "company";

  Future<void> _handleLocationPermission() async {
    setState(() {
      _isCheckingPermission = true;
      _showRecoveryOptions = false;
    });

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showPermissionRecoveryOptions(locationServiceDisabled: true);
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _showPermissionRecoveryOptions(
        permissionPermanentlyDenied:
            permission == LocationPermission.deniedForever,
      );
      return;
    }

    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (!mounted) return;
      context.go(
        "/confirm-location",
        extra: {
          "type": widget.type,
          "latitude": position.latitude,
          "longitude": position.longitude,
        },
      );
      return;
    }

    if (mounted) {
      setState(() => _isCheckingPermission = false);
    }
  }

  void _showPermissionRecoveryOptions({
    bool permissionPermanentlyDenied = false,
    bool locationServiceDisabled = false,
  }) {
    if (!mounted) return;
    setState(() {
      _isCheckingPermission = false;
      _showRecoveryOptions = true;
      _isPermissionPermanentlyDenied = permissionPermanentlyDenied;
      _isLocationServiceDisabled = locationServiceDisabled;
    });
  }

  Future<void> _openSettings() async {
    if (_isLocationServiceDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  void _continueWithoutLocation() {
    context.go("/confirm-location", extra: {"type": widget.type});
  }

  String get _lottiePath => AssetsManager.locationPermission;

  Color get _backgroundColor => const Color(0xffF7F7F7);

  Color get _primaryColor => const Color(0xff16396B);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recoveryMessage = _isLocationServiceDisabled
        ? l10n.enableGps
        : _isPermissionPermanentlyDenied
        ? l10n.locationPermissionDeniedForever
        : l10n.locationPermissionDenied;

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.p24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.sizeOf(context).height -
                  MediaQuery.paddingOf(context).vertical,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: AppSizes.w(260),
                  height: AppSizes.h(260),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Lottie.asset(
                    _lottiePath,
                    height: AppSizes.h(260),
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(height: AppSizes.h(40)),
                Text(
                  l10n.allowLocationAccess,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppSizes.sp(20),
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: AppSizes.h(16)),
                Text(
                  isWorker
                      ? l10n.workerLocationDescription
                      : l10n.customerLocationDescription,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppSizes.sp(13),
                    fontWeight: FontWeight.w400,
                    color: Colors.grey.shade600,
                    height: 1.8,
                  ),
                ),
                SizedBox(height: AppSizes.h(32)),
                if (_showRecoveryOptions) ...[
                  Text(
                    recoveryMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppSizes.sp(13),
                      color: Colors.red.shade700,
                      height: 1.6,
                    ),
                  ),
                  SizedBox(height: AppSizes.h(16)),
                ],
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.h(58),
                  child: ElevatedButton(
                    onPressed: _isCheckingPermission
                        ? null
                        : _handleLocationPermission,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.r16),
                      ),
                    ),
                    child: _isCheckingPermission
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            l10n.allowLocationAccess,
                            style: TextStyle(
                              fontSize: AppSizes.sp(16),
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                if (_showRecoveryOptions) ...[
                  SizedBox(height: AppSizes.h(12)),
                  SizedBox(
                    width: double.infinity,
                    height: AppSizes.h(54),
                    child: OutlinedButton(
                      onPressed: _openSettings,
                      child: Text(l10n.openLocationSettings),
                    ),
                  ),
                  SizedBox(height: AppSizes.h(8)),
                  TextButton(
                    onPressed: _continueWithoutLocation,
                    child: Text(l10n.continueWithoutLocation),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
