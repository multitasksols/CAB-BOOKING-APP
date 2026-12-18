import 'package:cab_booking/user/features/drawer/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:cab_booking/core/constants/google_api.dart';
import 'package:cab_booking/user/features/auth/network/api_client.dart';

import 'package:cab_booking/user/features/home/home_provider.dart';
import 'package:cab_booking/user/features/home/widgets/map_view.dart';
import 'package:cab_booking/user/features/home/widgets/home_services_grid.dart';
import 'package:cab_booking/user/features/home/widgets/recent_destinations_list.dart';

import 'package:cab_booking/user/features/tracking/booking_tracking_screen.dart';
import 'package:cab_booking/user/features/tracking/active_ride_provider.dart';
import 'package:cab_booking/user/features/history/history_screen.dart';
import 'package:cab_booking/user/features/settings/settings_screen.dart';
import 'package:cab_booking/user/features/support/support_screen.dart';

import 'package:cab_booking/user/features/location/location_permission_gate.dart';
import 'package:cab_booking/user/features/location/location_provider.dart';
import 'package:cab_booking/user/features/location/location_search_screen.dart';
import 'package:cab_booking/user/features/location/recent_places/recent_place.dart';
import 'package:cab_booking/user/features/location/recent_places/recent_places_service.dart';

import 'package:cab_booking/user/features/services/service_screen.dart';
import 'package:cab_booking/user/features/services/service_provider.dart';
import 'package:cab_booking/user/features/registration/school_transport_form_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class RideOption {
  final String title;
  final String subtitle;
  final String image;

  const RideOption({
    required this.title,
    required this.subtitle,
    required this.image,
  });
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int? _selectedRideIndex;
  bool _isResolvingRecentPlace = false;

  static const List<RideOption> _rideOptions = [
    RideOption(
      title: "City Ride",
      subtitle: "Go anywhere in the city",
      image: "assets/services/city_rides.png",
    ),
    RideOption(
      title: "School Transport",
      subtitle: "Safe rides for students",
      image: "assets/services/school_transport.png",
    ),
    RideOption(
      title: "Courier",
      subtitle: "Send packages quickly",
      image: "assets/services/courier.png",
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeLocation());
  }

  /// NOTE ON PERMISSION HANDLING: MapView (mounted as part of this screen's
  /// build) also fetches the device's current location on startup, and
  /// does so slightly earlier than this postFrameCallback fires. Both used
  /// to call Geolocator's permission check/request independently, which on
  /// a fresh install (permission not yet granted) meant two concurrent
  /// `requestPermission()` calls — the second one fails on many plugin
  /// versions, silently breaking whichever flow lost the race. That's why
  /// the pin previously wouldn't move / address wouldn't resolve on first
  /// install, but worked immediately after tapping the manual recenter
  /// button (permission was already granted by then).
  ///
  /// Fix: await the same LocationPermissionGate future MapView uses before
  /// doing anything permission-dependent here, so only one permission
  /// request is ever in flight — whichever caller starts first "wins" and
  /// everyone else just awaits that result.
  Future<void> _initializeLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      return;
    }

    final permission = await LocationPermissionGate.ensurePermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      debugPrint("⚠️ Location permission not granted: $permission");
      return;
    }

    // Try last known location first for fast UI setup without Gulberg delay
    final lastKnown = await Geolocator.getLastKnownPosition();
    if (lastKnown != null && mounted) {
      final lastLatLng = LatLng(lastKnown.latitude, lastKnown.longitude);
      if (ref.read(homeProvider).pickupLocation == null) {
        ref.read(homeProvider.notifier).updatePickup(
          address: "Fetching current address...",
          location: lastLatLng,
        );
      }
    }

    await ref.read(locationProvider.notifier).getCurrentLocation();
    final place = ref.read(locationProvider).selectedPlace;

    if (place != null && mounted) {
      ref
          .read(homeProvider.notifier)
          .updatePickup(
            address: place.name,
            location: LatLng(place.latitude, place.longitude),
          );
    }
    await ref.read(locationProvider.notifier).startLocationUpdates();
  }

  void _selectRide(int index) {
    setState(() => _selectedRideIndex = index);

    Future.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;

      // School Transport (index 1) opens the enrollment registration form
      // instead of the standard ride/courier booking flow.
      if (index == 1) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SchoolTransportFormScreen()),
        ).then((_) {
          if (mounted) setState(() => _selectedRideIndex = null);
        });
        return;
      }

      final isCourier = index == 2;
      final serviceName = isCourier ? "Courier" : "Ride";
      final serviceSubtitle = isCourier
          ? "Book a courier delivery"
          : "Book a ride";

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LocationSearchScreen(
            isPickup: false,
            serviceIndex: isCourier ? 2 : 0,
            serviceName: serviceName,
            serviceSubtitle: serviceSubtitle,
          ),
        ),
      ).then((_) {
        if (mounted) setState(() => _selectedRideIndex = null);
      });
    });
  }

  /// Uses Google's Geocoding API directly (same key already used for
  /// Directions in service_provider.dart) instead of the `geocoding`
  /// plugin's native on-device geocoder, which is unreliable on many
  /// Android devices/emulators without Play Services and inconsistent
  /// for oddly formatted addresses.
  Future<LatLng?> _geocodeAddress(String address) async {
    // Reuses the same Dio client service_provider.dart already uses
    // successfully for Directions calls to this same host, instead of a
    // bare Dio() instance.
    final dio = ref.read(apiClientProvider).dio;

    for (int attempt = 1; attempt <= 2; attempt++) {
      try {
        final response = await dio.get(
          "https://maps.googleapis.com/maps/api/geocode/json",
          queryParameters: {"address": address, "key": GoogleApi.apiKey},
        );

        final status = response.data["status"];
        final results = response.data["results"] as List?;

        if (response.statusCode == 200 &&
            status == "OK" &&
            results != null &&
            results.isNotEmpty) {
          final location = results[0]["geometry"]["location"];
          return LatLng(
            double.tryParse(location["lat"]?.toString() ?? "0") ?? 0.0,
            double.tryParse(location["lng"]?.toString() ?? "0") ?? 0.0,
          );
        }

        debugPrint("⚠️ Geocoding API status for '$address': $status");
        return null; // A real API response (not a network failure) — no point retrying.
      } catch (e) {
        debugPrint(
          "❌ Geocoding API error (attempt $attempt) for '$address': $e",
        );
        if (attempt < 2) {
          // Transient DNS/network blip — brief pause then retry once.
          await Future.delayed(const Duration(seconds: 1));
          continue;
        }
        return null;
      }
    }
    return null;
  }

  /// Recent destinations only carry a text address (no lat/lng), so this
  /// resolves coordinates first, then feeds the same homeProvider /
  /// serviceProvider pipeline `_selectPlace` uses in LocationSearchScreen,
  /// and jumps straight to ServiceScreen.
  Future<void> _onRecentPlaceTap(RecentPlace place) async {
    if (_isResolvingRecentPlace) return;

    final homeState = ref.read(homeProvider);
    if (homeState.pickupLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Still getting your current location — try again in a moment.",
          ),
        ),
      );
      return;
    }

    setState(() => _isResolvingRecentPlace = true);

    BuildContext? dialogContext;
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (ctx) {
        dialogContext = ctx;
        return const Center(child: CircularProgressIndicator());
      },
    );

    try {
      final destinationLatLng = await _geocodeAddress(place.address);
      if (destinationLatLng == null) {
        throw Exception("No coordinates found for this address");
      }

      final homeNotifier = ref.read(homeProvider.notifier);
      await homeNotifier.updateDestination(
        address: place.address,
        location: destinationLatLng,
      );

      final updatedHomeState = ref.read(homeProvider);

      if (!mounted) return;
      _closeLoadingDialog(dialogContext);

      ref
          .read(serviceProvider.notifier)
          .initialize(
            serviceName: "Ride",
            pickup: updatedHomeState.pickup,
            destination: updatedHomeState.destination,
            pickupLatLng: updatedHomeState.pickupLocation,
            destinationLatLng:
                updatedHomeState.destinationLocation ?? destinationLatLng,
          );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ServiceScreen(
            serviceIndex: 0,
            serviceName: "Ride",
            serviceSubtitle: "Book a ride",
            pickupAddress: updatedHomeState.pickup,
            destinationAddress: updatedHomeState.destination,
            serviceColor: const Color.fromARGB(255, 235, 152, 64),
            serviceIcon: Icons.directions_car,
          ),
        ),
      );
    } catch (e) {
      debugPrint("❌ Failed to resolve recent destination: $e");
      _closeLoadingDialog(dialogContext);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't locate that address. Please search again."),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isResolvingRecentPlace = false);
    }
  }

  /// Closes the loading dialog using the SAME navigator it was opened on
  /// (root navigator), rather than the screen's own `context`. Popping via
  /// the wrong navigator can either miss the dialog entirely (leaving it
  /// stuck open) or pop the wrong route on apps with nested navigators.
  void _closeLoadingDialog(BuildContext? dialogContext) {
    if (dialogContext == null) return;
    final navigator = Navigator.of(dialogContext, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  Widget _buildQuickAction({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFD8A37),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 28,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsLayout(BuildContext context, int destinationsCount) {
    final actions = [
      {
        "icon": Icons.pin_drop_outlined,
        "label": "Track",
        "onTap": () {
          final activeBookingId = ref.read(activeRideProvider);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookingTrackingScreen(
                bookingId: activeBookingId ?? '',
              ),
            ),
          );
        },
      },
      {
        "icon": Icons.history,
        "label": "History",
        "onTap": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HistoryScreen()),
          );
        },
      },
      {
        "icon": Icons.settings_outlined,
        "label": "Settings",
        "onTap": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          );
        },
      },
      {
        "icon": Icons.support_agent,
        "label": "Support",
        "onTap": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SupportScreen()),
          );
        },
      },
    ];

    if (destinationsCount >= 2) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: actions.map((a) {
          return _buildQuickAction(
            context: context,
            icon: a["icon"] as IconData,
            label: a["label"] as String,
            onTap: a["onTap"] as VoidCallback,
          );
        }).toList(),
      );
    }

    final isMedium = destinationsCount == 1;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: isMedium ? 2.2 : 1.1,
      children: actions.map((a) {
        return GestureDetector(
          onTap: a["onTap"] as VoidCallback,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: isMedium
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFD8A37).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          a["icon"] as IconData,
                          size: 24,
                          color: const Color(0xFFFD8A37),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        a["label"] as String,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFD8A37).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          a["icon"] as IconData,
                          size: 36,
                          color: const Color(0xFFFD8A37),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        a["label"] as String,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 35,
            height: MediaQuery.of(context).size.height * 0.52,
            child: const MapView(mode: MapMode.home),
          ),

          Positioned.fill(
            child: SafeArea(
              top: false,
              child: DraggableScrollableSheet(
                expand: false,
                initialChildSize: .48,
                minChildSize: .48,
                maxChildSize: .94,
                snapSizes: const [.48, .94],
                snap: true,
                builder: (context, scrollController) {
                  return Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(34),
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          width: 47,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        const SizedBox(height: 12),

                        Expanded(
                          child: FutureBuilder<List<RecentPlace>>(
                            future: RecentPlacesService().getPlaces(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const Center(
                                  child: CircularProgressIndicator(color: Color(0xFFFD8A37)),
                                );
                              }

                              final recentPlaces = snapshot.data!;
                              final hasPlaces = recentPlaces.isNotEmpty;

                              return ListView(
                                controller: scrollController,
                                physics: const ClampingScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(15, 0, 15, 30),
                                children: [
                                  HomeServicesGrid(
                                    rideOptions: _rideOptions,
                                    selectedRideIndex: _selectedRideIndex,
                                    onRideSelected: _selectRide,
                                  ),
                                  const SizedBox(height: 25),
                                  if (hasPlaces) ...[
                                    RecentDestinationsList(
                                      places: recentPlaces,
                                      onPlaceTap: _onRecentPlaceTap,
                                    ),
                                    const SizedBox(height: 25),
                                  ],
                                  const Text(
                                    "Quick Actions",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 15),
                                  _buildQuickActionsLayout(context, recentPlaces.length),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
