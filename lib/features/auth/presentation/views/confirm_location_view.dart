import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fixgo/core/helper/get_address_from_latLng.dart';
import 'package:fixgo/features/auth/presentation/widgets/address_details_bottom_sheet.dart';
import 'package:fixgo/features/auth/presentation/widgets/location_confirmation_sections.dart';

class ConfirmLocationView extends StatefulWidget {
  final String type;
  final double? latitude;
  final double? longitude;

  const ConfirmLocationView({
    super.key,
    required this.type,
    this.latitude,
    this.longitude,
  });

  @override
  State<ConfirmLocationView> createState() => _ConfirmLocationViewState();
}

class _ConfirmLocationViewState extends State<ConfirmLocationView> {
  static const LatLng _defaultMapCenter = LatLng(23.5880, 58.3829);

  Map<String, String> address = {};
  LatLng? _selectedPosition;

  @override
  void initState() {
    super.initState();
    final latitude = widget.latitude;
    final longitude = widget.longitude;
    if (latitude != null && longitude != null) {
      final position = LatLng(latitude, longitude);
      _selectedPosition = position;
      loadAddress(position);
    }
  }

  Future<void> loadAddress(LatLng position) async {
    final result = await getAddressParts(position.latitude, position.longitude);

    if (!mounted || _selectedPosition != position) return;
    setState(() {
      address = result;
    });
  }

  void _selectLocation(LatLng position) {
    setState(() {
      _selectedPosition = position;
      address = {};
    });
    loadAddress(position);
  }

  void _showAddressDetails() {
    final position = _selectedPosition;
    if (position == null) return;

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return AddressDetailsBottomSheet(
          address: address,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedPosition = _selectedPosition;
    if (kIsWeb && widget.latitude != null && widget.longitude != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: WebLocationConfirmationContent(
            onBack: () => context.pop(),
            onAddAddressDetails: _showAddressDetails,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LocationMapSection(
                initialPosition: selectedPosition ?? _defaultMapCenter,
                selectedPosition: selectedPosition,
                onLocationSelected: _selectLocation,
                onBack: () => context.pop(),
              ),
            ),
            AddressConfirmationPanel(
              address: address,
              isLocationSelected: selectedPosition != null,
              onAddAddressDetails: _showAddressDetails,
            ),
          ],
        ),
      ),
    );
  }
}
