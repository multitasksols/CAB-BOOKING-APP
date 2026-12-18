import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../location/location_provider.dart';

class SavedPlaceMapPickerScreen extends ConsumerStatefulWidget {
  const SavedPlaceMapPickerScreen({super.key});

  @override
  ConsumerState<SavedPlaceMapPickerScreen> createState() =>
      _SavedPlaceMapPickerScreenState();
}

class _SavedPlaceMapPickerScreenState
    extends ConsumerState<SavedPlaceMapPickerScreen> {
  GoogleMapController? _mapController;
  LatLng _cameraTarget = const LatLng(-33.8688, 151.2093); // Default Sydney
  bool _isMoving = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifier = ref.read(locationProvider.notifier);
      if (ref.read(locationProvider).currentPosition == null) {
        await notifier.getCurrentLocation();
      }

      final current = ref.read(locationProvider).currentPosition;
      if (current != null) {
        _cameraTarget = LatLng(current.latitude, current.longitude);
        await notifier.reverseGeocode(current.latitude, current.longitude);

        if (_mapController != null) {
          _mapController!.moveCamera(CameraUpdate.newLatLng(_cameraTarget));
        }
        if (mounted) setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  void _confirm() {
    final selectedPlace = ref.read(locationProvider).selectedPlace;
    final addressName = selectedPlace?.name.isNotEmpty == true
        ? selectedPlace!.name
        : "Selected Location";
    final lat = selectedPlace?.latitude ?? _cameraTarget.latitude;
    final lng = selectedPlace?.longitude ?? _cameraTarget.longitude;

    Navigator.pop(context, {
      'address': addressName,
      'latitude': lat,
      'longitude': lng,
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedPlace = ref.watch(locationProvider).selectedPlace;
    final currentAddress = _isMoving
        ? "Selecting location..."
        : (selectedPlace?.name.isEmpty ?? true)
            ? "Locating..."
            : selectedPlace!.name;

    final displayLat = selectedPlace?.latitude ?? _cameraTarget.latitude;
    final displayLng = selectedPlace?.longitude ?? _cameraTarget.longitude;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pick Location on Map"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // 1. Google Map Canvas
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _cameraTarget,
              zoom: 16,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onCameraMoveStarted: () {
              setState(() => _isMoving = true);
            },
            onCameraMove: (position) {
              _cameraTarget = position.target;
            },
            onCameraIdle: () {
              setState(() => _isMoving = false);
              _debounceTimer?.cancel();
              _debounceTimer = Timer(const Duration(milliseconds: 500), () {
                ref
                    .read(locationProvider.notifier)
                    .reverseGeocode(_cameraTarget.latitude, _cameraTarget.longitude);
              });
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),

          // 2. Center-Locked Pin & Floating Address Card
          Align(
            alignment: Alignment.center,
            child: Container(
              transform: Matrix4.translationValues(0.0, -26.0, 0.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      currentAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.black, size: 16),
                  Container(
                    width: 2.5,
                    height: 12,
                    color: const Color(0xFFFD8A37),
                  ),
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFD8A37),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. My Location Button
          Positioned(
            right: 16,
            bottom: 190,
            child: FloatingActionButton.small(
              heroTag: 'saved_place_recenter',
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFFD8A37),
              onPressed: () async {
                try {
                  final pos = await Geolocator.getCurrentPosition(
                    desiredAccuracy: LocationAccuracy.high,
                  );
                  final latLng = LatLng(pos.latitude, pos.longitude);
                  _mapController?.animateCamera(
                    CameraUpdate.newLatLngZoom(latLng, 16.5),
                  );
                  ref.read(locationProvider.notifier).reverseGeocode(pos.latitude, pos.longitude);
                } catch (e) {
                  debugPrint("Recenter error: $e");
                }
              },
              child: const Icon(Icons.my_location),
            ),
          ),

          // 4. Bottom Confirmation Panel
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.place, color: Color(0xFFFD8A37), size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          currentAddress,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.my_location_rounded, size: 14, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          "Lat: ${displayLat.toStringAsFixed(5)}, Lng: ${displayLng.toStringAsFixed(5)}",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFD8A37),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isMoving ? null : _confirm,
                      child: const Text(
                        "Confirm Location",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
