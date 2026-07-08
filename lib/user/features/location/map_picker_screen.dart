import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../home/home_provider.dart';
import '../services/service_screen.dart';
import 'location_provider.dart';

class MapPickerScreen extends ConsumerStatefulWidget {
  final bool isPickup;
  final int serviceIndex;
  final String serviceName;
  final String serviceSubtitle;

  const MapPickerScreen({
    super.key,
    required this.isPickup,
    required this.serviceIndex,
    required this.serviceName,
    required this.serviceSubtitle,
  });

  @override
  ConsumerState<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends ConsumerState<MapPickerScreen> {
  final MapController _mapController = MapController();

  LatLng _selectedLocation = const LatLng(31.5204, 74.3587);
  String _selectedAddress = "Loading location...";
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeLocation();
    });
  }

  Future<void> _initializeLocation() async {
    setState(() => _loading = true);

    await ref.read(locationProvider.notifier).getCurrentLocation();

    final place = ref.read(locationProvider).selectedPlace;

    if (place != null) {
      _selectedLocation = LatLng(place.latitude, place.longitude);
      _selectedAddress = place.name;

      _mapController.move(_selectedLocation, 16);
    }

    setState(() => _loading = false);
  }

  Future<void> _updateAddress(LatLng position) async {
    setState(() => _loading = true);

    await ref
        .read(locationProvider.notifier)
        .reverseGeocode(position.latitude, position.longitude);

    final place = ref.read(locationProvider).selectedPlace;

    if (place != null) {
      _selectedLocation = position;
      _selectedAddress = place.name;
    }

    setState(() => _loading = false);
  }

  Future<void> _confirmLocation() async {
    print("CONFIRM CLICKED");
    print("isPickup: ${widget.isPickup}");

    final homeNotifier = ref.read(homeProvider.notifier);

    if (widget.isPickup) {
      print("PICKUP FLOW");
      await homeNotifier.updatePickup(
        address: _selectedAddress,
        location: _selectedLocation,
      );

      Navigator.pop(context);
      return;
    }

    print("DESTINATION FLOW");

    await homeNotifier.updateDestination(
      address: _selectedAddress,
      location: _selectedLocation,
    );

    final home = ref.read(homeProvider);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceScreen(
          serviceIndex: widget.serviceIndex,
          serviceName: widget.serviceName,
          serviceSubtitle: widget.serviceSubtitle,
          pickupAddress: home.pickup,
          destinationAddress: home.destination,
          serviceColor: const Color(0xff18C15F),
          serviceIcon: Icons.directions_car,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black87,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.isPickup ? "Select Pickup" : "Select Destination",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLocation,
              initialZoom: 16,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
              onMapEvent: (event) {
                if (event is MapEventMoveEnd) {
                  _updateAddress(_mapController.camera.center);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: "com.example.cab_booking",
              ),
            ],
          ),

          const Center(
            child: IgnorePointer(
              child: Icon(Icons.location_pin, color: Colors.red, size: 48),
            ),
          ),

          Positioned(
            right: 16,
            bottom: 180,
            child: FloatingActionButton.small(
              backgroundColor: Colors.white,
              onPressed: _initializeLocation,
              child: const Icon(Icons.my_location, color: Colors.black),
            ),
          ),

          if (_loading) const Center(child: CircularProgressIndicator()),

          Positioned(
            left: 16,
            right: 16,
            bottom: 90,
            child: Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Selected Location",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedAddress,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: SafeArea(
              child: SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: _loading ? null : _confirmLocation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFD8A37),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    widget.isPickup ? "Confirm Pickup" : "Confirm Destination",
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
