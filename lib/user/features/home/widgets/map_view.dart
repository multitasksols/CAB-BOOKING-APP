import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:async';
import 'package:cab_booking/user/features/home/widgets/map_menu_button.dart';
import 'package:cab_booking/user/features/location/location_permission_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../home_provider.dart';
import 'package:cab_booking/user/features/location/location_provider.dart';
import 'package:cab_booking/user/features/notifications/providers/notification_provider.dart';
import 'package:cab_booking/user/features/notifications/notification_screen.dart';

enum MapMode { home, service }

class MapView extends ConsumerStatefulWidget {
  final MapMode mode;

  const MapView({super.key, required this.mode});

  @override
  ConsumerState<MapView> createState() => _MapViewState();
}

class _MapViewState extends ConsumerState<MapView> {
  GoogleMapController? _mapController;
  BitmapDescriptor? _customYellowMarker;

  LatLng? _currentCenter;
  bool _isMoving = false;
  Timer? _debounceTimer;

  // This MapView's own authoritative "have we centered on the real GPS fix
  // yet" flag. Centering is driven directly off Geolocator inside this
  // widget instead of reacting to homeProvider.pickupLocation, because
  // HomeScreen ALSO writes to that same provider (via a different location
  // source) and whichever one wins the race would otherwise lock the
  // camera onto whatever it resolved first — sometimes a coarse/cached fix
  // instead of the real GPS position.
  bool _didInitialCenter = false;
  LatLng? _pendingInitialCenter;

  @override
  void initState() {
    super.initState();
    _initCurrentLocation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getBytesFromCanvas(30, 30).then((bytes) {
        setState(() {
          _customYellowMarker = BitmapDescriptor.fromBytes(bytes);
        });
      });
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  /// Fetches the device's real GPS location on screen boot and centers the
  /// map on it directly — this is the single source of truth for initial
  /// camera centering, decoupled from homeProvider races.
  ///
  /// Permission is requested through LocationPermissionGate rather than
  /// calling Geolocator directly, since HomeScreen kicks off its own
  /// location fetch at almost the same moment (its postFrameCallback runs
  /// right after this initState). Without the shared gate, both would fire
  /// Geolocator.requestPermission() concurrently on a fresh install, and
  /// the losing call would fail — leaving the pin unmoved and the address
  /// stuck on "Locating...".
  Future<void> _initCurrentLocation() async {
    try {
      final permission = await LocationPermissionGate.ensurePermission();

      if (permission == LocationPermission.deniedForever) {
        debugPrint(
          "⚠️ Location permission permanently denied — cannot center map. "
          "User must enable it from system settings.",
        );
        return;
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        // Fast path: try last known position first so map opens immediately at current location without jumping from Gulberg
        Position? lastKnown = await Geolocator.getLastKnownPosition();
        if (lastKnown != null && !_didInitialCenter) {
          final fastLatLng = LatLng(lastKnown.latitude, lastKnown.longitude);
          debugPrint("📍 Got fast last known location: $fastLatLng");
          _centerMapOnLocation(fastLatLng, isInstant: true);
          ref
              .read(homeProvider.notifier)
              .updatePickup(
                address: "Fetching current address...",
                location: fastLatLng,
              );
          _reverseGeocodePosition(fastLatLng);
        }

        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        final initialLatLng = LatLng(position.latitude, position.longitude);
        debugPrint("📍 Got real GPS fix: $initialLatLng");

        _centerMapOnLocation(initialLatLng, isInstant: true);

        // Still feed this into shared state so pickup address/marker etc.
        // stay in sync app-wide — but centering no longer depends on it.
        ref
            .read(homeProvider.notifier)
            .updatePickup(
              address: "Fetching current address...",
              location: initialLatLng,
            );
        _reverseGeocodePosition(initialLatLng);
      } else {
        debugPrint("⚠️ Location permission not granted: $permission");
      }
    } catch (e) {
      debugPrint("Startup location initialization failed: $e");
    }
  }

  /// Centers the camera on [target] on startup. Uses moveCamera for instant positioning
  /// (no smooth animation panning from default location).
  void _centerMapOnLocation(LatLng target, {bool isInstant = true}) {
    if (_mapController != null) {
      _didInitialCenter = true;
      if (isInstant) {
        _mapController!.moveCamera(CameraUpdate.newLatLngZoom(target, 16));
      } else {
        _mapController!.animateCamera(CameraUpdate.newLatLngZoom(target, 16));
      }
    } else {
      _pendingInitialCenter = target;
    }
  }

  Future<Uint8List> _getBytesFromCanvas(int width, int height) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final double radius = width / 2.0;

    final Paint shadowPaint = Paint()
      ..color = const Color(0xFFFD8A37).withOpacity(0.3);
    canvas.drawCircle(Offset(radius, radius), radius, shadowPaint);

    final Paint circlePaint = Paint()..color = const Color(0xFFFD8A37);
    canvas.drawCircle(Offset(radius, radius), radius - 4, circlePaint);

    final Paint centerWhitePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(radius, radius), radius - 10, centerWhitePaint);

    final ui.Image image = await pictureRecorder.endRecording().toImage(
      width,
      height,
    );
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    return byteData!.buffer.asUint8List();
  }

  void _fitMapBounds(LatLng pickup, LatLng destination) {
    if (_mapController == null) return;

    LatLngBounds bounds;
    if (pickup.latitude > destination.latitude &&
        pickup.longitude > destination.longitude) {
      bounds = LatLngBounds(southwest: destination, northeast: pickup);
    } else if (pickup.longitude > destination.longitude) {
      bounds = LatLngBounds(
        southwest: LatLng(pickup.latitude, destination.longitude),
        northeast: LatLng(destination.latitude, pickup.longitude),
      );
    } else if (pickup.latitude > destination.latitude) {
      bounds = LatLngBounds(
        southwest: LatLng(destination.latitude, pickup.longitude),
        northeast: LatLng(pickup.latitude, destination.longitude),
      );
    } else {
      bounds = LatLngBounds(southwest: pickup, northeast: destination);
    }

    _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
  }

  Future<void> _reverseGeocodePosition(LatLng location) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );
      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;
        List<String> parts = [];

        // 1. Get the subLocality / Sector / Block name (e.g., "Gulberg III", "Phase 5")
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          parts.add(place.subLocality!);
        }

        // 2. Get the main Locality / City name (e.g., "Lahore")
        if (place.locality != null && place.locality!.isNotEmpty) {
          parts.add(place.locality!);
        }

        // 3. Fallback to street name ONLY if we couldn't find a proper neighborhood sector
        if (parts.isEmpty && place.street != null && place.street!.isNotEmpty) {
          parts.add(place.street!);
        }

        // Combine the clean pieces together
        String cleanAddress = parts.join(", ");

        // Remove any leftover random house numbers, plot prefixes, or standalone codes (e.g., "242c", "12-A")
        cleanAddress = cleanAddress
            .replaceAll(RegExp(r'\b\d+[a-zA-Z]?\b[-,\s]*'), '')
            .trim();

        // Clean up any double commas or leading/trailing separators left over from stripping numbers
        cleanAddress = cleanAddress
            .replaceAll(RegExp(r'^,\s*|,\s*$,'), '')
            .replaceAll(RegExp(r',\s*,'), ', ')
            .trim();

        // Final ultimate fallback safety catch
        if (cleanAddress.isEmpty || cleanAddress == ",") {
          cleanAddress = place.subAdministrativeArea ?? "Selected Location";
        }

        ref
            .read(homeProvider.notifier)
            .updatePickup(address: cleanAddress, location: location);
      }
    } catch (e) {
      debugPrint("Geocoding lookup failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeProvider);
    final locationState = ref.watch(locationProvider);

    final LatLng? pickup = home.pickupLocation ??
        (locationState.currentPosition != null
            ? LatLng(
                locationState.currentPosition!.latitude,
                locationState.currentPosition!.longitude,
              )
            : null);

    if (widget.mode == MapMode.home && pickup == null) {
      return Container(
        color: const Color(0xFFF5F5F5),
        child: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFFFD8A37),
          ),
        ),
      );
    }

    final effectivePickup = pickup ?? const LatLng(31.5204, 74.3587);

    ref.listen(homeProvider, (previous, next) {
      if (_mapController == null || _isMoving) return;
      if (widget.mode == MapMode.service &&
          next.pickupLocation != null &&
          next.destinationLocation != null) {
        _fitMapBounds(next.pickupLocation!, next.destinationLocation!);
      }
    });

    return Stack(
      children: [
        // 1. MAP CANVAS
        GoogleMap(
          initialCameraPosition: CameraPosition(target: effectivePickup, zoom: 16),
          onMapCreated: (controller) {
            _mapController = controller;

            // Apply whichever centering target is ready at this point:
            // either a GPS fix that arrived before the map finished
            // initializing (_pendingInitialCenter), or nothing yet (in
            // which case _centerMapOnLocation will run once the GPS fix
            // arrives later, since _mapController is now non-null).
            if (widget.mode == MapMode.home &&
                !_didInitialCenter &&
                _pendingInitialCenter != null) {
              _didInitialCenter = true;
              controller.moveCamera(
                CameraUpdate.newLatLngZoom(_pendingInitialCenter!, 16),
              );
            }

            if (widget.mode == MapMode.service &&
                home.pickupLocation != null &&
                home.destinationLocation != null) {
              _fitMapBounds(home.pickupLocation!, home.destinationLocation!);
            }
          },
          myLocationEnabled: false,
          myLocationButtonEnabled: false,
          compassEnabled: true,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,

          onCameraMoveStarted: () {
            setState(() {
              _isMoving = true;
            });
          },
          onCameraMove: (CameraPosition position) {
            _currentCenter = position.target;
          },
          onCameraIdle: () {
            setState(() {
              _isMoving = false;
            });

            if (_currentCenter != null && widget.mode == MapMode.home) {
              _debounceTimer?.cancel();
              _debounceTimer = Timer(const Duration(milliseconds: 500), () {
                _reverseGeocodePosition(_currentCenter!);
              });
            }
          },

          markers: {
            if (widget.mode == MapMode.service && home.pickupLocation != null)
              Marker(
                markerId: const MarkerId("pickup"),
                position: home.pickupLocation!,
                icon:
                    _customYellowMarker ??
                    BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueYellow,
                    ),
                anchor: const Offset(0.5, 0.5),
              ),
            if (widget.mode == MapMode.service &&
                home.destinationLocation != null)
              Marker(
                markerId: const MarkerId("destination"),
                position: home.destinationLocation!,
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueRed,
                ),
              ),
          },
          polylines: {
            if (widget.mode == MapMode.service && home.routePoints.isNotEmpty)
              Polyline(
                polylineId: const PolylineId("route"),
                color: const Color(0xFFFD8A37),
                width: 5,
                points: home.routePoints,
              ),
          },
        ),

        // 2. INDRIVE CORE LAYOUT: CENTER-LOCKED PIN & ADJOINING FLOATING BUBBLE CARD
        if (widget.mode == MapMode.home)
          Align(
            alignment: Alignment.center,
            child: Container(
              transform: Matrix4.translationValues(0.0, -26.0, 0.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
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
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      _isMoving
                          ? "Selecting location..."
                          : (home.pickup.isEmpty ? "Locating..." : home.pickup),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  CustomPaint(
                    size: const Size(12, 6),
                    painter: _TrianglePainter(Colors.black),
                  ),

                  Container(
                    width: 2.5,
                    height: 12,
                    color: const Color(0xFFFD8A37),
                  ),

                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFD8A37),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFD8A37).withOpacity(0.4),
                          blurRadius: 6,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

        if (widget.mode == MapMode.home) const MapMenuButton(),

        if (widget.mode == MapMode.home)
          Positioned(
            top: 16,
            right: 16,
            child: Material(
              elevation: 6,
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  // Mark all notifications as read locally
                  ref.read(notificationProvider.notifier).markAllAsRead();
                  
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationScreen(),
                    ),
                  );
                },
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.notifications_none, size: 28),
                      Consumer(
                        builder: (context, ref, child) {
                          final unreadCount =
                              ref.watch(unreadNotificationCountProvider);
                          return Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                unreadCount > 9 ? '9+' : unreadCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // GPS RE-CENTER BUTTON
        Positioned(
          right: 16,
          top: 300,
          child: Material(
            elevation: 6,
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () async {
                try {
                  Position position = await Geolocator.getCurrentPosition(
                    desiredAccuracy: LocationAccuracy.high,
                  );
                  final userLatLng = LatLng(
                    position.latitude,
                    position.longitude,
                  );

                  _mapController?.animateCamera(
                    CameraUpdate.newLatLngZoom(userLatLng, 16.5),
                  );

                  _currentCenter = userLatLng;
                  _reverseGeocodePosition(userLatLng);
                } catch (e) {
                  debugPrint("GPS Recenter action failed: $e");
                  if (home.pickupLocation != null) {
                    _mapController?.animateCamera(
                      CameraUpdate.newLatLngZoom(home.pickupLocation!, 16.5),
                    );
                  }
                }
              },
              child: const SizedBox(
                width: 54,
                height: 54,
                child: Icon(Icons.my_location, color: Color(0xFFFD8A37)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
