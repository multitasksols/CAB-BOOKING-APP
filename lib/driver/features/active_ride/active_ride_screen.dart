import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cab_booking/core/constants/google_api.dart';
import 'package:cab_booking/driver/features/profile/providers/driver_profile_provider.dart';
import 'package:cab_booking/user/features/chat/chat_screen.dart';
import 'models/active_ride_model.dart';
import 'providers/active_ride_provider.dart';

class ActiveRideScreen extends ConsumerStatefulWidget {
  final String? bookingId;
  final String? passengerName;
  final String? passengerPhone;
  final double? passengerRating;
  final String? pickupAddress;
  final String? dropAddress;
  final double? fare;
  final double? pickupLat;
  final double? pickupLng;
  final double? dropLat;
  final double? dropLng;

  const ActiveRideScreen({
    super.key,
    this.bookingId,
    this.passengerName,
    this.passengerPhone,
    this.passengerRating,
    this.pickupAddress,
    this.dropAddress,
    this.fare,
    this.pickupLat,
    this.pickupLng,
    this.dropLat,
    this.dropLng,
  });

  @override
  ConsumerState<ActiveRideScreen> createState() => _ActiveRideScreenState();
}

class _ActiveRideScreenState extends ConsumerState<ActiveRideScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final Color _accentOrange = const Color(0xFFFD8A37);
  StreamSubscription<Position>? _positionStreamSub;

  late final LatLng _pickupLatLng;
  late final LatLng _dropLatLng;
  late LatLng _driverLatLng;

  List<LatLng> _driverToPickupRoutePoints = [];
  List<LatLng> _pickupToDropRoutePoints = [];

  @override
  void initState() {
    super.initState();

    _pickupLatLng = LatLng(
      widget.pickupLat ?? 31.5204,
      widget.pickupLng ?? 74.3587,
    );
    _dropLatLng = LatLng(
      widget.dropLat ?? 31.4804,
      widget.dropLng ?? 74.3215,
    );
    _driverLatLng = LatLng(
      _pickupLatLng.latitude + 0.004,
      _pickupLatLng.longitude + 0.004,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final initialRide = ActiveRideModel(
        bookingId: widget.bookingId ?? "TRP12345",
        passengerName: widget.passengerName ?? "Ali Raza",
        passengerPhone: widget.passengerPhone ?? "+92 300 9876543",
        passengerRating: widget.passengerRating ?? 4.8,
        passengerImage: "",
        pickupAddress: widget.pickupAddress ?? "Main Boulevard, DHA Phase 6",
        dropAddress: widget.dropAddress ?? "Liberty Market, Gulberg III",
        fare: widget.fare ?? 520.0,
        paymentMethod: "Cash",
        pickupLat: _pickupLatLng.latitude,
        pickupLng: _pickupLatLng.longitude,
        dropLat: _dropLatLng.latitude,
        dropLng: _dropLatLng.longitude,
        status: DriverRideStatus.accepted,
      );

      ref.read(activeRideProvider.notifier).setActiveRide(initialRide);
    });

    _initRealDriverLocationAndRoutes();
  }

  @override
  void dispose() {
    _positionStreamSub?.cancel();
    super.dispose();
  }

  Future<void> _initRealDriverLocationAndRoutes() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
          );
          setState(() {
            _driverLatLng = LatLng(pos.latitude, pos.longitude);
          });

          _positionStreamSub = Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 10,
            ),
          ).listen((position) {
            if (mounted) {
              setState(() {
                _driverLatLng = LatLng(position.latitude, position.longitude);
                _updateRouteAndMarkers();
              });
            }
          });
        }
      }
    } catch (e) {
      debugPrint("⚠️ Driver location error: $e");
    }

    await _fetchRoadRoutes();
    _updateRouteAndMarkers();
    _updateCameraBounds();
  }

  Future<void> _fetchRoadRoutes() async {
    final segment1 = await _getRoadDirections(_driverLatLng, _pickupLatLng);
    final segment2 = await _getRoadDirections(_pickupLatLng, _dropLatLng);

    if (mounted) {
      setState(() {
        _driverToPickupRoutePoints = segment1;
        _pickupToDropRoutePoints = segment2;
        _updateRouteAndMarkers();
      });
    }
  }

  Future<List<LatLng>> _getRoadDirections(LatLng origin, LatLng destination) async {
    try {
      final dio = Dio();
      final response = await dio.get(
        "https://maps.googleapis.com/maps/api/directions/json",
        queryParameters: {
          "origin": "${origin.latitude},${origin.longitude}",
          "destination": "${destination.latitude},${destination.longitude}",
          "key": GoogleApi.apiKey,
        },
      );

      if (response.statusCode == 200 && response.data["routes"] != null) {
        final List routes = response.data["routes"];
        if (routes.isNotEmpty) {
          final String encodedPolyline = routes[0]["overview_polyline"]["points"];
          final decoded = PolylinePoints.decodePolyline(encodedPolyline);
          final points = decoded.map((p) => LatLng(p.latitude, p.longitude)).toList();
          if (points.isNotEmpty) return points;
        }
      }
    } catch (e) {
      debugPrint("⚠️ Directions API error: $e");
    }
    return [origin, destination];
  }

  void _updateRouteAndMarkers() {
    _markers.clear();
    _markers.addAll([
      Marker(
        markerId: const MarkerId('driver_cab'),
        position: _driverLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: "Driver Pointer (You)"),
      ),
      Marker(
        markerId: const MarkerId('pickup'),
        position: _pickupLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(title: "Pickup: ${widget.pickupAddress ?? 'DHA Phase 6'}"),
      ),
      Marker(
        markerId: const MarkerId('drop'),
        position: _dropLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: InfoWindow(title: "Drop: ${widget.dropAddress ?? 'Liberty Market'}"),
      ),
    ]);

    _polylines.clear();
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('driver_to_pickup'),
        points: _driverToPickupRoutePoints.isNotEmpty
            ? _driverToPickupRoutePoints
            : [_driverLatLng, _pickupLatLng],
        color: const Color(0xFFFD8A37),
        width: 5,
      ),
    );
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('pickup_to_drop'),
        points: _pickupToDropRoutePoints.isNotEmpty
            ? _pickupToDropRoutePoints
            : [_pickupLatLng, _dropLatLng],
        color: const Color(0xFF1E88E5),
        width: 6,
        jointType: JointType.round,
      ),
    );
  }


  void _updateCameraBounds() {
    if (_mapController == null) return;
    final lats = [_driverLatLng.latitude, _pickupLatLng.latitude, _dropLatLng.latitude];
    final lngs = [_driverLatLng.longitude, _pickupLatLng.longitude, _dropLatLng.longitude];
    lats.sort();
    lngs.sort();

    final bounds = LatLngBounds(
      southwest: LatLng(lats.first, lngs.first),
      northeast: LatLng(lats.last, lngs.last),
    );

    _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
  }

  Future<void> _handlePrimaryButton(ActiveRideModel ride) async {
    final notifier = ref.read(activeRideProvider.notifier);
    final driverProfile = ref.read(driverProfileProvider).profile;
    final driverId = driverProfile.id.isNotEmpty ? driverProfile.id : null;

    if (ride.status == DriverRideStatus.accepted) {
      final success = await notifier.markEnRoute(driverId: driverId);
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Heading to pickup location. Passenger & Admin notified!"),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF1E88E5),
          ),
        );
      }
    } else if (ride.status == DriverRideStatus.enRoute) {
      final success = await notifier.markArrived(driverId: driverId);
      if (mounted && success) {
        setState(() {
          _driverLatLng = _pickupLatLng;
          _updateRouteAndMarkers();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Arrived at pickup location! Passenger & Admin notified."),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
          ),
        );
      }
    } else if (ride.status == DriverRideStatus.arrived) {
      final success = await notifier.startRide(driverId: driverId);
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Passenger picked up! Trip started. Driving to dropoff..."),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFFFD8A37),
          ),
        );
      }
    } else if (ride.status == DriverRideStatus.inProgress) {
      final success = await notifier.endRide(driverId: driverId);
      if (mounted && success) {
        setState(() {
          _driverLatLng = _dropLatLng;
          _updateRouteAndMarkers();
        });
        _showRideCompletionDialog(ride.fare);
      }
    }
  }

  void _showRideCompletionDialog(double fare) {
    int selectedRating = 5;
    final TextEditingController commentController = TextEditingController();
    bool isSubmittingFeedback = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              title: const Center(
                child: Text(
                  "Ride Completed!",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE2F6EA),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 48),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Earnings: AUD ${fare.toStringAsFixed(0)}",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _accentOrange,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text(
                      "Rate Passenger Feedback",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        final starIndex = index + 1;
                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              selectedRating = starIndex;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: Icon(
                              starIndex <= selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                              color: Colors.amber,
                              size: 34,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: commentController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: "Optional comment (e.g. On time, polite)",
                        hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isSubmittingFeedback
                        ? null
                        : () async {
                            setDialogState(() {
                              isSubmittingFeedback = true;
                            });
                            await ref.read(activeRideProvider.notifier).submitFeedback(
                                  rating: selectedRating,
                                  comments: commentController.text.trim(),
                                );
                            ref.read(activeRideProvider.notifier).clearRide();
                            if (context.mounted) {
                              Navigator.pop(context); // Close dialog
                              Navigator.pop(context); // Go back to Driver HomeScreen
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isSubmittingFeedback
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text("Submit & Return Home", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getButtonTitle(DriverRideStatus status) {
    switch (status) {
      case DriverRideStatus.accepted:
        return "Head to Pickup";
      case DriverRideStatus.enRoute:
        return "I Have Arrived";
      case DriverRideStatus.arrived:
        return "Start Trip";
      case DriverRideStatus.inProgress:
        return "End Trip";
      case DriverRideStatus.completed:
        return "Trip Completed";
      case DriverRideStatus.cancelled:
        return "Cancelled";
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeState = ref.watch(activeRideProvider);
    final ride = activeState.activeRide;

    final String displayBookingId = ride?.bookingId ?? widget.bookingId ?? "TRP12345";
    final String passengerName = ride?.passengerName ?? widget.passengerName ?? "Ali Raza";
    final String passengerPhone = ride?.passengerPhone ?? widget.passengerPhone ?? "+92 300 9876543";
    final double passengerRating = ride?.passengerRating ?? widget.passengerRating ?? 4.8;
    final String pickupAddress = ride?.pickupAddress ?? widget.pickupAddress ?? "Main Boulevard, DHA Phase 6";
    final String dropAddress = ride?.dropAddress ?? widget.dropAddress ?? "Liberty Market, Gulberg III";
    final DriverRideStatus currentStatus = ride?.status ?? DriverRideStatus.accepted;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Full screen Map with route
          Positioned.fill(
            child: GoogleMap(
              padding: const EdgeInsets.only(top: 100, bottom: 350),
              initialCameraPosition: CameraPosition(
                target: LatLng(
                  (_pickupLatLng.latitude + _dropLatLng.latitude) / 2,
                  (_pickupLatLng.longitude + _dropLatLng.longitude) / 2,
                ),
                zoom: 13,
              ),
              markers: _markers,
              polylines: _polylines,
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              onMapCreated: (controller) {
                _mapController = controller;
                Future.delayed(const Duration(milliseconds: 300), () {
                  _updateCameraBounds();
                });
              },
            ),
          ),

          // 2. Custom Trip Header with safety shield
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentStatus == DriverRideStatus.inProgress
                              ? "Trip in Progress"
                              : currentStatus == DriverRideStatus.arrived
                                  ? "Arrived at Pickup"
                                  : "Heading to Pickup",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "ID: #$displayBookingId",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.shield_outlined, color: Colors.blueAccent, size: 20),
                  ),
                ],
              ),
            ),
          ),

          // 3. Bottom Panel detailing passenger trip info
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Rider Profile Card
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white,
                        backgroundImage: AssetImage('assets/images/app_logo.jpeg'),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              passengerName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  passengerRating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Phone button
                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Calling $passengerPhone...")),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0F1F5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.phone_rounded, color: Colors.black87, size: 20),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Message button
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                bookingId: displayBookingId,
                                driverName: passengerName,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0F1F5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.chat_bubble_outline_rounded, color: Colors.black87, size: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(height: 1),
                  const SizedBox(height: 18),

                  // Route Addresses
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Pickup", style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(pickupAddress, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Drop", style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(dropAddress, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Single full-width Primary Action Button (Cancel Trip button removed)
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: (activeState.isLoading || ride == null)
                          ? null
                          : () => _handlePrimaryButton(ride),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accentOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: activeState.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : Text(
                              _getButtonTitle(currentStatus),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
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
