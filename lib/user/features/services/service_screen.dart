import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cab_booking/user/features/booking_form/booking_form_screen.dart';
import 'package:cab_booking/user/features/location/location_search_screen.dart';
import 'service_provider.dart';

// Shared brand accent — used for the route polyline, Continue button, and
// fare badges so they all stay visually in sync.
const Color kAccentOrange = Color(0xFFFD8A37);

class ServiceScreen extends ConsumerStatefulWidget {
  final int serviceIndex;
  final String serviceName;
  final String serviceSubtitle;
  final String pickupAddress;
  final String destinationAddress;
  final Color serviceColor;
  final IconData serviceIcon;

  const ServiceScreen({
    super.key,
    required this.serviceIndex,
    required this.serviceName,
    required this.serviceSubtitle,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.serviceColor,
    required this.serviceIcon,
  });

  @override
  ConsumerState<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends ConsumerState<ServiceScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  List<LatLng> _polylineCoordinates = [];
  bool _isLoadingRoute = true;

  int _currentFare = 0;
  bool _isFareInitialized = false;
  double _sheetExtent = 0.35;
  bool get _isCourierFlow => widget.serviceName.toLowerCase() == 'courier';

  Future<void> _refreshFareFromRoute() async {
    if (!mounted) return;

    final serviceState = ref.read(serviceProvider);
    if (serviceState.pickupLatLng == null ||
        serviceState.destinationLatLng == null) {
      return;
    }

    final routeDetails = await ref
        .read(serviceProvider.notifier)
        .getRouteDetails(
          serviceState.pickupLatLng!,
          serviceState.destinationLatLng!,
        );

    if (!mounted || routeDetails == null) {
      return;
    }

    await ref
        .read(serviceProvider.notifier)
        .fetchFareEstimates(
          distanceKm: routeDetails.distanceKm,
          durationMins: routeDetails.durationMins,
        );

    if (!mounted) return;

    final updatedState = ref.read(serviceProvider);
    final vehiclesList = updatedState.backendVehicles;
    if (vehiclesList.isEmpty) return;

    final safeVehicleIndex = updatedState.selectedVehicle.clamp(
      0,
      vehiclesList.length - 1,
    );
    setState(() {
      _currentFare = _resolveFare(updatedState, vehiclesList[safeVehicleIndex]);
      _isFareInitialized = true;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(serviceProvider.notifier).fetchBackendVehicles();
      await _initMapRoute();
      await _refreshFareFromRoute();
    });
  }

  Future<void> _initMapRoute() async {
    final serviceState = ref.read(serviceProvider);
    final pickup = serviceState.pickupLatLng ?? const LatLng(31.5204, 74.3587);
    final destination =
        serviceState.destinationLatLng ?? const LatLng(31.4804, 74.3215);

    _markers.addAll([
      Marker(
        markerId: const MarkerId('pickup_marker'),
        position: pickup,
        infoWindow: InfoWindow(
          title: 'Pickup Location',
          snippet: widget.pickupAddress,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
      Marker(
        markerId: const MarkerId('destination_marker'),
        position: destination,
        infoWindow: InfoWindow(
          title: 'Destination Location',
          snippet: widget.destinationAddress,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ),
    ]);

    final serviceNotifier = ref.read(serviceProvider.notifier);

    // 🎯 Single Directions call now gives us the polyline AND the
    // distance/duration the backend needs for fare estimation.
    final routeDetails = await serviceNotifier.getRouteDetails(
      pickup,
      destination,
    );

    if (_isCourierFlow && routeDetails != null) {
      debugPrint('📦 Courier route ready for delivery booking');
    }

    if (routeDetails != null && routeDetails.polylinePoints.isNotEmpty) {
      _polylineCoordinates = routeDetails.polylinePoints;
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('route_path'),
          visible: true,
          points: _polylineCoordinates,
          color: kAccentOrange,
          width: 7,
          jointType: JointType.round,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
        ),
      );

      // Now fetch fares using the real distance/duration from this route.
      await serviceNotifier.fetchFareEstimates(
        distanceKm: routeDetails.distanceKm,
        durationMins: routeDetails.durationMins,
      );
    } else {
      debugPrint('⚠️ Could not resolve route details — skipping fare fetch.');
    }

    if (mounted) {
      setState(() {
        _isLoadingRoute = false;
      });
    }

    _zoomToFitRoute(pickup, destination);
  }

  void _zoomToFitRoute(LatLng pickup, LatLng destination) {
    if (_mapController == null) return;

    final southWestLat = math.min(pickup.latitude, destination.latitude);
    final southWestLng = math.min(pickup.longitude, destination.longitude);
    final northEastLat = math.max(pickup.latitude, destination.latitude);
    final northEastLng = math.max(pickup.longitude, destination.longitude);

    final bounds = LatLngBounds(
      southwest: LatLng(southWestLat, southWestLng),
      northeast: LatLng(northEastLat, northEastLng),
    );

    Future.delayed(const Duration(milliseconds: 200), () {
      if (_mapController != null) {
        _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80));
      }
    });
  }

  /// Prefers the live backend fare estimate for this vehicle; falls back to
  /// the old local calculation only if the backend hasn't returned one yet
  /// (e.g. the estimate-fare call failed).
  int _resolveFare(ServiceState serviceState, BackendVehicle vehicle) {
    return resolveDisplayFare(
      incomingFare: _currentFare,
      serviceState: serviceState,
      vehicle: vehicle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final serviceState = ref.watch(serviceProvider);
    final vehiclesList = serviceState.backendVehicles;
    final safeVehicleIndex = vehiclesList.isEmpty
        ? 0
        : serviceState.selectedVehicle.clamp(0, vehiclesList.length - 1);
    final screenHeight = MediaQuery.of(context).size.height;

    // 🎯 FIX: this now only fires *after* fareEstimates has actually been
    // populated (or fetchFareEstimates has genuinely finished/failed),
    // because isLoadingFares is set to true as soon as vehicles load.
    if (vehiclesList.isNotEmpty &&
        !_isFareInitialized &&
        !serviceState.isLoadingFares) {
      final estimated =
          serviceState.fareEstimates[vehiclesList[safeVehicleIndex].id];
      if (estimated != null) {
        _currentFare = estimated.round();
      } else {
        _currentFare = _resolveFare(
          serviceState,
          vehiclesList[safeVehicleIndex],
        );
      }
      _isFareInitialized = true;
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(31.5204, 74.3587),
                zoom: 13,
              ),
              markers: _markers,
              polylines: _polylines,
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              mapToolbarEnabled: false,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 90,
                bottom: screenHeight * (_sheetExtent - 0.05),
              ),
              onMapCreated: (controller) {
                _mapController = controller;
                if (!_isLoadingRoute) {
                  final pickup =
                      serviceState.pickupLatLng ??
                      const LatLng(31.5204, 74.3587);
                  final destination =
                      serviceState.destinationLatLng ??
                      const LatLng(31.4804, 74.3215);
                  _zoomToFitRoute(pickup, destination);
                }
              },
            ),
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.10),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.black87,
                  size: 22,
                ),
              ),
            ),
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 72,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: kAccentOrange,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          widget.pickupAddress.isNotEmpty
                              ? widget.pickupAddress
                              : "Shahrah Nazaria-e-Pakistan 183",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LocationSearchScreen(
                                isPickup: true,
                                serviceIndex: widget.serviceIndex,
                                serviceName: widget.serviceName,
                                serviceSubtitle: widget.serviceSubtitle,
                              ),
                            ),
                          );
                        },
                        child: const Icon(
                          Icons.add_circle_outline_rounded,
                          color: kAccentOrange,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        const SizedBox(width: 4),
                        SizedBox(
                          height: 14,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 1.5,
                                  style: BorderStyle.solid,
                                ),
                              ),
                            ),
                            child: const SizedBox(width: 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: kAccentOrange,
                        size: 18,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.destinationAddress.isNotEmpty
                              ? widget.destinationAddress
                              : "Street 2 ~9 min.",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LocationSearchScreen(
                                isPickup: false,
                                serviceIndex: widget.serviceIndex,
                                serviceName: widget.serviceName,
                                serviceSubtitle: widget.serviceSubtitle,
                              ),
                            ),
                          );
                        },
                        child: const Icon(
                          Icons.add_circle_outline_rounded,
                          color: kAccentOrange,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (_isLoadingRoute)
            Center(
              child: Card(
                color: Colors.white,
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: widget.serviceColor,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        "Generating route line...",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          NotificationListener<DraggableScrollableNotification>(
            onNotification: (notification) {
              setState(() {
                _sheetExtent = notification.extent;
              });
              return true;
            },
            child: DraggableScrollableSheet(
              initialChildSize: 0.35,
              minChildSize: 0.35,
              maxChildSize: 0.85,
              snap: true,
              snapSizes: const [0.35, 0.85],
              builder: (BuildContext context, ScrollController panelScrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 20,
                        offset: Offset(0, -6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _isCourierFlow
                                  ? "Choose courier details"
                                  : "Choose a ride",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            if (vehiclesList.isNotEmpty)
                              Text(
                                "${vehiclesList.length} options",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      Expanded(
                        child: serviceState.isLoadingVehicles
                            ? const Center(child: CircularProgressIndicator())
                            : vehiclesList.isEmpty
                            ? const Center(
                                child: Text("No live service options found."),
                              )
                            : ListView.builder(
                                controller: panelScrollController,
                                padding: EdgeInsets.zero,
                                itemCount: vehiclesList.length,
                                itemBuilder: (context, index) {
                                  final vehicle = vehiclesList[index];
                                  final isSelected = index == safeVehicleIndex;

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0,
                                      vertical: 6.0,
                                    ),
                                    child: GestureDetector(
                                      onTap: () {
                                        ref
                                            .read(serviceProvider.notifier)
                                            .selectVehicle(index);
                                        setState(() {
                                          _currentFare = _resolveFare(
                                            serviceState,
                                            vehicle,
                                          );
                                        });
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? kAccentOrange.withOpacity(0.08)
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: isSelected
                                                ? kAccentOrange
                                                : Colors.grey.shade200,
                                            width: isSelected ? 2.0 : 1.2,
                                          ),
                                          boxShadow: isSelected
                                              ? [
                                                  BoxShadow(
                                                    color: kAccentOrange
                                                        .withOpacity(0.15),
                                                    blurRadius: 12,
                                                    offset: const Offset(0, 4),
                                                  ),
                                                ]
                                              : [],
                                        ),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  width: 64,
                                                  height: 52,
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey.shade50,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          14,
                                                        ),
                                                  ),
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          14,
                                                        ),
                                                    child: Image.network(
                                                      'https://sydneysilvertaxicabs.com.au${vehicle.imageUrl}',
                                                      fit: BoxFit.cover,
                                                      errorBuilder:
                                                          (_, __, ___) => Icon(
                                                            vehicle.serviceType
                                                                    .toLowerCase()
                                                                    .contains(
                                                                      'vip',
                                                                    )
                                                                ? Icons.stars
                                                                : Icons
                                                                      .directions_car,
                                                            size: 30,
                                                            color: isSelected
                                                                ? kAccentOrange
                                                                : Colors.grey,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 14),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Text(
                                                            vehicle.serviceType,
                                                            style:
                                                                const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 16,
                                                                  color: Colors
                                                                      .black87,
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal: 7,
                                                                  vertical: 3,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color: kAccentOrange
                                                                  .withOpacity(
                                                                    0.12,
                                                                  ),
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    8,
                                                                  ),
                                                            ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                const Icon(
                                                                  Icons.person,
                                                                  size: 13,
                                                                  color:
                                                                      kAccentOrange,
                                                                ),
                                                                const SizedBox(
                                                                  width: 3,
                                                                ),
                                                                Text(
                                                                  "${vehicle.capacity}",
                                                                  style: const TextStyle(
                                                                    color:
                                                                        kAccentOrange,
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        "${vehicle.make} ${vehicle.model}",
                                                        style: TextStyle(
                                                          color: Colors
                                                              .grey
                                                              .shade600,
                                                          fontSize: 12,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 8,
                                                              vertical: 2,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: Colors
                                                              .green
                                                              .shade50,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                        child: Text(
                                                          vehicle.status,
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: Colors
                                                                .green
                                                                .shade700,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (isSelected) ...[
                                              const SizedBox(height: 12),
                                              serviceState.isLoadingFares
                                                  ? Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 14,
                                                          ),
                                                      alignment:
                                                          Alignment.center,
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          const SizedBox(
                                                            width: 16,
                                                            height: 16,
                                                            child: CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                              color:
                                                                  kAccentOrange,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 10,
                                                          ),
                                                          Text(
                                                            "Calculating fare...",
                                                            style: TextStyle(
                                                              fontSize: 13,
                                                              color: Colors
                                                                  .grey
                                                                  .shade600,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                  : Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 8,
                                                            horizontal: 12,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              16,
                                                            ),
                                                        border: Border.all(
                                                          color: Colors
                                                              .grey
                                                              .shade200,
                                                        ),
                                                      ),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Column(
                                                            children: [
                                                              Text(
                                                                "Fare Price: AUD $_currentFare",
                                                                style: const TextStyle(
                                                                  fontSize: 20,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .black87,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),

                      Container(
                        color: Colors.white,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            12,
                            16,
                            MediaQuery.of(context).padding.bottom + 12,
                          ),
                          child: ElevatedButton(
                            onPressed: vehiclesList.isEmpty
                                ? null
                                : () {
                                    final selectedVehicle =
                                        vehiclesList[safeVehicleIndex];
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => BookingFormScreen(
                                          initialPickup: widget.pickupAddress,
                                          initialDestination:
                                              widget.destinationAddress,
                                          selectedService: _isCourierFlow
                                              ? 'DELIVERY'
                                              : selectedVehicle.serviceType,
                                          selectedVehicle: _isCourierFlow
                                              ? null
                                              : selectedVehicle,
                                          fare: _currentFare,
                                          pickupLatLng:
                                              serviceState.pickupLatLng,
                                          destinationLatLng:
                                              serviceState.destinationLatLng,
                                          isCourierFlow: _isCourierFlow,
                                        ),
                                      ),
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kAccentOrange,
                              disabledBackgroundColor: Colors.grey.shade300,
                              minimumSize: const Size.fromHeight(54),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              _isCourierFlow
                                  ? "Continue to courier booking"
                                  : "Continue",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
