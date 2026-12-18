import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../booking_form/booking_form_screen.dart';
import '../home/home_provider.dart';
import '../services/service_screen.dart';
import '../services/service_provider.dart';
import 'location_provider.dart';

class MapPickerScreen extends ConsumerStatefulWidget {
  final bool isPickup;
  final int serviceIndex;
  final String serviceName;
  final String serviceSubtitle;
  final bool isSelectionOnly;

  const MapPickerScreen({
    super.key,
    required this.isPickup,
    required this.serviceIndex,
    required this.serviceName,
    required this.serviceSubtitle,
    this.isSelectionOnly = false,
  });

  @override
  ConsumerState<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends ConsumerState<MapPickerScreen> {
  GoogleMapController? _mapController;
  LatLng _cameraTarget = const LatLng(
    31.5204,
    74.3587,
  ); // Default fallback coordinate
  LatLng? _lastReverseLocation;
  bool _isMoving = false;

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
        _lastReverseLocation = _cameraTarget;

        await notifier.reverseGeocode(current.latitude, current.longitude);

        if (_mapController != null) {
          _mapController!.animateCamera(CameraUpdate.newLatLng(_cameraTarget));
        }

        setState(() {});
      }
    });
  }

  Future<void> _confirmLocation() async {
    final selectedPlace = ref.read(locationProvider).selectedPlace;
    if (selectedPlace == null) return;

    final homeNotifier = ref.read(homeProvider.notifier);
    final pickedLatLng = LatLng(
      selectedPlace.latitude,
      selectedPlace.longitude,
    );

    if (widget.isPickup) {
      await homeNotifier.updatePickup(
        address: selectedPlace.name,
        location: pickedLatLng,
      );
    } else {
      await homeNotifier.updateDestination(
        address: selectedPlace.name,
        location: pickedLatLng,
      );
    }

    final homeState = ref.read(homeProvider);

    if (!mounted) return;

    if (homeState.pickup.isNotEmpty && homeState.destination.isNotEmpty) {
      final serviceNotifier = ref.read(serviceProvider.notifier);

      serviceNotifier.initialize(
        serviceName: widget.serviceName,
        pickup: homeState.pickup,
        destination: homeState.destination,
        pickupLatLng: homeState.pickupLocation,
        destinationLatLng: homeState.destinationLocation,
      );
      
      if (widget.isSelectionOnly) {
        if (!mounted) return;
        Navigator.pop(context, selectedPlace.name);
        return;
      }

      final isCourier = widget.serviceName.toLowerCase() == 'courier';

      if (isCourier) {
        final pickupLatLng = homeState.pickupLocation;
        final destinationLatLng = homeState.destinationLocation;

        // Courier has no vehicle list here (fetchBackendVehicles/
        // fetchFareEstimates are never called on this screen), so
        // resolveDisplayFare's vehicle-based fallback doesn't apply —
        // it needs the same real distance-based estimate the search-based
        // courier flow uses in location_search_screen.dart.
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        );

        int courierFare = 0;
        try {
          if (pickupLatLng != null && destinationLatLng != null) {
            final routeDetails = await serviceNotifier.getRouteDetails(
              pickupLatLng,
              destinationLatLng,
            );

            if (routeDetails != null) {
              final fare = await serviceNotifier.estimateFareForServiceType(
                serviceType: 'DELIVERY',
                distanceKm: routeDetails.distanceKm,
                durationMins: routeDetails.durationMins,
              );
              if (fare != null && fare > 0) {
                courierFare = fare.round();
              } else {
                courierFare = (15.0 + (routeDetails.distanceKm * 2.5)).round();
              }
            } else {
              courierFare = 25;
            }
          }
        } catch (e) {
          debugPrint('❌ Courier fare estimation failed (map picker): $e');
        }

        if (!mounted) return;
        Navigator.pop(context); // close loading dialog

        if (courierFare == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Couldn't calculate the delivery fare — please check your connection and try again.",
              ),
            ),
          );
        }

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => BookingFormScreen(
              initialPickup: homeState.pickup,
              initialDestination: homeState.destination,
              selectedService: 'DELIVERY',
              fare: courierFare,
              pickupLatLng: pickupLatLng,
              destinationLatLng: destinationLatLng,
              isCourierFlow: true,
            ),
          ),
          (route) => route.isFirst,
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => ServiceScreen(
              serviceIndex: widget.serviceIndex,
              serviceName: widget.serviceName,
              serviceSubtitle: widget.serviceSubtitle,
              pickupAddress: homeState.pickup,
              destinationAddress: homeState.destination,
              serviceColor: const Color(0xff18C15F),
              serviceIcon: Icons.directions_car,
            ),
          ),
          (route) => route.isFirst,
        );
      }
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationState = ref.watch(locationProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.isPickup ? "Pin Pickup Point" : "Pin Destination Point",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // 1. Google Map View Layer
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _cameraTarget,
              zoom: 16,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: false,
            mapToolbarEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onCameraMoveStarted: () {
              if (!_isMoving) {
                setState(() {
                  _isMoving = true;
                });
              }
            },
            onCameraMove: (position) {
              _cameraTarget = position.target;
            },
            onCameraIdle: () async {
              setState(() {
                _isMoving = false;
              });

              if (_lastReverseLocation != null) {
                final lat =
                    (_cameraTarget.latitude - _lastReverseLocation!.latitude)
                        .abs();
                final lng =
                    (_cameraTarget.longitude - _lastReverseLocation!.longitude)
                        .abs();

                // Skip geocoding if the camera barely drifted
                if (lat < 0.00005 && lng < 0.00005) {
                  return;
                }
              }

              _lastReverseLocation = _cameraTarget;

              await ref
                  .read(locationProvider.notifier)
                  .reverseGeocode(
                    _cameraTarget.latitude,
                    _cameraTarget.longitude,
                  );
            },
          ),

          // 2. Centered Pin Layer
          Center(
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                transform: Matrix4.translationValues(0, _isMoving ? -18 : 0, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 52,
                      color: widget.isPickup
                          ? kAccentOrange
                          : Colors.deepOrange,
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. Floating GPS Current Location Button
          Positioned(
            right: 16,
            bottom:
                210, // Adjusted layout position to seat above the new bottom card
            child: FloatingActionButton(
              heroTag: "currentLocation",
              mini: true,
              backgroundColor: Colors.white,
              elevation: 5,
              onPressed: () async {
                final notifier = ref.read(locationProvider.notifier);
                await notifier.getCurrentLocation();

                final current = ref.read(locationProvider).currentPosition;
                if (current == null) return;

                final target = LatLng(current.latitude, current.longitude);
                _cameraTarget = target;

                _mapController?.animateCamera(
                  CameraUpdate.newCameraPosition(
                    CameraPosition(target: target, zoom: 17),
                  ),
                );

                await notifier.reverseGeocode(
                  current.latitude,
                  current.longitude,
                );
              },
              child: const Icon(Icons.my_location, color: kAccentOrange),
            ),
          ),

          // 4. Fixed Address & Confirmation Bottom Sheet Panel
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.pin_drop,
                          color: widget.isPickup
                              ? kAccentOrange
                              : Colors.deepOrange,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.isPickup
                              ? "Pickup Address"
                              : "Destination Address",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: locationState.isLoading
                          ? const SizedBox(
                              height: 40,
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: kAccentOrange,
                                  ),
                                ),
                              ),
                            )
                          : SizedBox(
                              height: 40,
                              width: double.infinity,
                              child: Text(
                                locationState.selectedPlace?.name ??
                                    "Locating area...",
                                key: ValueKey(
                                  locationState.selectedPlace?.name,
                                ),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed:
                          locationState.isLoading ||
                              locationState.selectedPlace == null
                          ? null
                          : _confirmLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kAccentOrange,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey[300],
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        widget.isPickup
                            ? "Confirm Pickup"
                            : "Confirm Destination",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
