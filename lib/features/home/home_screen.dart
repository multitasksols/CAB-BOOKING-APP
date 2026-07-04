import 'package:cab_booking/features/location/recent_places/recent_place.dart';
import 'package:cab_booking/features/location/recent_places/recent_places_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:cab_booking/features/home/home_provider.dart';
import 'package:cab_booking/features/home/widgets/map_view.dart';
import 'package:cab_booking/features/home/widgets/ride_option_tile.dart';

import 'package:cab_booking/features/location/location_provider.dart';
import 'package:cab_booking/features/location/location_search_screen.dart';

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

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final enabled = await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        if (mounted) {
          await _showLocationDialog();
        }
        return;
      }

      await ref.read(locationProvider.notifier).getCurrentLocation();

      final place = ref.read(locationProvider).selectedPlace;

      if (place != null) {
        ref
            .read(homeProvider.notifier)
            .updatePickup(
              address: place.name,
              location: LatLng(place.latitude, place.longitude),
            );
      }

      await ref.read(locationProvider.notifier).startLocationUpdates();
    });
  }

  Future<void> _showLocationDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Row(
            children: [
              Icon(Icons.location_off_rounded, color: Colors.red),
              SizedBox(width: 10),
              Text("Location Required"),
            ],
          ),
          content: const Text(
            "Location services are disabled.\n\n"
            "Please enable your location to continue.",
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
        );
      },
    );
  }

  void _selectRide(int index) {
    setState(() {
      _selectedRideIndex = index;
    });

    Future.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LocationSearchScreen(
            isPickup: false, // or false depending on flow
            serviceIndex: 0,
            serviceName: "Ride",
            serviceSubtitle: "Book a ride",
          ),
        ),
      ).then((_) {
        if (!mounted) return;

        setState(() {
          _selectedRideIndex = null;
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// MAP
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: MediaQuery.of(context).size.height * 0.52,
            child: const MapView(mode: MapMode.home),
          ),

          /// BOTTOM SHEET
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
                    // padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(34),
                      ),
                    ),
                    child: Container(
                      // padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ListView(
                        controller: scrollController,
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 30),
                        children: [
                          /// HANDLE
                          Center(
                            child: Container(
                              width: 47,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                          SizedBox(height: 10),

                          /// SERVICES
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 249, 248, 248),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: SizedBox(
                              height: 220,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  /// LEFT BIG CARD
                                  Expanded(
                                    flex: 2,
                                    child: RideOptionTile(
                                      title: _rideOptions[0].title,
                                      subtitle: _rideOptions[0].subtitle,
                                      image: _rideOptions[0].image,
                                      selected: _selectedRideIndex == 0,
                                      onTap: () => _selectRide(0),
                                      large: true,
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  /// RIGHT COLUMN
                                  Expanded(
                                    flex: 1,
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: RideOptionTile(
                                            title: _rideOptions[1].title,
                                            subtitle: "",
                                            image: _rideOptions[1].image,
                                            selected: _selectedRideIndex == 1,
                                            onTap: () => _selectRide(1),
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        Expanded(
                                          child: RideOptionTile(
                                            title: _rideOptions[2].title,
                                            subtitle: "",
                                            image: _rideOptions[2].image,
                                            selected: _selectedRideIndex == 2,
                                            onTap: () => _selectRide(2),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // const SizedBox(height: 18),

                          // /// SEARCH CARD
                          // Container(
                          //   decoration: BoxDecoration(
                          //     borderRadius: BorderRadius.circular(20),
                          //   ),
                          //   child: DestinationSearch(
                          //     backgroundColor: Colors.grey,
                          //     pickupAddress: home.pickup,
                          //     destinationAddress: home.destination,
                          //     onPickupTap: () => _showLocationAction("pickup"),
                          //     onDestinationTap: () =>
                          //         _showLocationAction("destination"),
                          //   ),
                          // ),
                          const SizedBox(height: 20),

                          FutureBuilder<List<RecentPlace>>(
                            future: RecentPlacesService().getPlaces(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              final recentPlaces = snapshot.data!;

                              if (recentPlaces.isEmpty) {
                                return Card(
                                  elevation: 0,
                                  color: Colors.grey.shade50,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const ListTile(
                                    leading: Icon(Icons.history),
                                    title: Text("No recent destinations"),
                                    subtitle: Text(
                                      "Your recent trips will appear here",
                                    ),
                                  ),
                                );
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(
                                      left: 8,
                                      bottom: 12,
                                    ),
                                    child: Text(
                                      "Recent Destinations",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),

                                  ...recentPlaces.map((place) {
                                    return Card(
                                      elevation: 0,
                                      margin: const EdgeInsets.only(bottom: 10),
                                      color: Colors.grey.shade50,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: ListTile(
                                        leading: const CircleAvatar(
                                          backgroundColor: Color(0xffF3F3F3),
                                          child: Icon(Icons.history),
                                        ),
                                        title: Text(place.title),
                                        subtitle: Text(
                                          place.address,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        onTap: () {},
                                      ),
                                    );
                                  }),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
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
