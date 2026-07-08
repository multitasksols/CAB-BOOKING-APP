import 'package:cab_booking/user/features/drawer/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:cab_booking/user/features/home/home_provider.dart';
import 'package:cab_booking/user/features/home/widgets/map_view.dart';
import 'package:cab_booking/user/features/home/widgets/home_services_grid.dart';
import 'package:cab_booking/user/features/home/widgets/recent_destinations_list.dart';

import 'package:cab_booking/user/features/location/location_provider.dart';
import 'package:cab_booking/user/features/location/location_search_screen.dart';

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

  static const List<RideOption> _rideOptions = [
    RideOption(
      title: "City Ride",
      subtitle: "Go anywhere in the city",
      image: "assets/services/city_rides.png",
    ),
    RideOption(
      title: "City to City",
      subtitle: "Travel between cities",
      image: "assets/services/city_to_city.png",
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

  Future<void> _initializeLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      if (mounted) await _showLocationDialog();
      return;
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

  Future<void> _showLocationDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.location_off_rounded, color: Colors.red),
            SizedBox(width: 10),
            Text("Location Required"),
          ],
        ),
        content: const Text(
          "Location services are disabled.\n\nPlease enable your location to continue.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.openLocationSettings();
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

  void _selectRide(int index) {
    setState(() => _selectedRideIndex = index);

    Future.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const LocationSearchScreen(
            isPickup: false,
            serviceIndex: 0,
            serviceName: "Ride",
            serviceSubtitle: "Book a ride",
          ),
        ),
      ).then((_) {
        if (mounted) setState(() => _selectedRideIndex = null);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          /// MAP BACKGROUND
          Positioned(
            left: 0,
            right: 0,
            top: 35,
            height: MediaQuery.of(context).size.height * 0.52,
            child: const MapView(mode: MapMode.home),
          ),

          /// DRIFT MODAL PANEL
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
                        /// Fixed Drag Handle Pill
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

                        /// Main Scrollable Content
                        Expanded(
                          child: ListView(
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
                              RecentDestinationsList(
                                onPlaceTap: (place) {
                                  // TODO: Handle recent destination click action
                                },
                              ),
                            ],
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
