import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../home/home_provider.dart';
import '../services/service_screen.dart';
import 'location_provider.dart';
import 'map_picker_screen.dart';
import 'models/place_model.dart';

import 'widgets/route_search_card.dart';
import 'widgets/place_tile.dart';
import 'widgets/empty_search_widget.dart';
import 'widgets/loading_widget.dart';

class LocationSearchScreen extends ConsumerStatefulWidget {
  final bool isPickup;
  final int serviceIndex;
  final String serviceName;
  final String serviceSubtitle;

  const LocationSearchScreen({
    super.key,
    required this.isPickup,
    required this.serviceIndex,
    required this.serviceName,
    required this.serviceSubtitle,
  });

  @override
  ConsumerState<LocationSearchScreen> createState() =>
      _LocationSearchScreenState();
}

class _LocationSearchScreenState extends ConsumerState<LocationSearchScreen> {
  late final TextEditingController _pickupController;
  late final TextEditingController _destinationController;
  bool _isSearchingPickup = false;

  @override
  void initState() {
    super.initState();
    _pickupController = TextEditingController();
    _destinationController = TextEditingController();
    _isSearchingPickup = widget.isPickup;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final homeState = ref.read(homeProvider);
      _pickupController.text = homeState.pickup;

      if (homeState.pickup.isEmpty) {
        await ref.read(locationProvider.notifier).getCurrentLocation();
        final place = ref.read(locationProvider).selectedPlace;
        if (place != null) {
          _pickupController.text = place.name;
          await ref
              .read(homeProvider.notifier)
              .updatePickup(
                address: place.name,
                location: LatLng(place.latitude, place.longitude),
              );
        }
      }
    });
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _onSearchInputChanged(String query) {
    setState(() {});
    if (query.trim().isNotEmpty) {
      ref.read(locationProvider.notifier).searchPlaces(query);
    }
  }

  void _navigateToMapPicker(bool pickingPickup) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(
          isPickup: pickingPickup,
          serviceIndex: widget.serviceIndex,
          serviceName: widget.serviceName,
          serviceSubtitle: widget.serviceSubtitle,
        ),
      ),
    );
  }

  Future<void> _selectPlace(PlaceModel place) async {
    final homeNotifier = ref.read(homeProvider.notifier);

    if (_isSearchingPickup) {
      _pickupController.text = place.name;
      await homeNotifier.updatePickup(
        address: place.name,
        location: LatLng(place.latitude, place.longitude),
      );

      setState(() {
        _isSearchingPickup = false;
      });
      ref
          .read(locationProvider.notifier)
          .searchPlaces(_destinationController.text);
      return;
    } else {
      _destinationController.text = place.name;
      await homeNotifier.updateDestination(
        address: place.name,
        location: LatLng(place.latitude, place.longitude),
      );
    }

    final homeState = ref.read(homeProvider);

    if (homeState.pickupLocation != null &&
        homeState.destinationLocation != null) {
      final route = await homeNotifier.fetchRoute(
        homeState.pickupLocation!,
        homeState.destinationLocation!,
      );
      homeNotifier.setRoute(route);
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceScreen(
          serviceIndex: widget.serviceIndex,
          serviceName: widget.serviceName,
          serviceSubtitle: widget.serviceSubtitle,
          pickupAddress: homeState.pickup,
          destinationAddress: homeState.destinationLocation != null
              ? homeState.destination
              : place.name,
          serviceColor: const Color(0xff18C15F),
          serviceIcon: Icons.directions_car,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(locationProvider);
    final currentActiveText = _isSearchingPickup
        ? _pickupController.text
        : _destinationController.text;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          "Enter your route",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: Colors.grey.shade100,
              radius: 18,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.close, color: Colors.black87, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Render input card configuration exactly matching Screenshot_20260701-100956.png
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: CustomRouteSearchCard(
              pickupController: _pickupController,
              destinationController: _destinationController,
              isPickupActive: _isSearchingPickup,
              onPickupMapTap: () => _navigateToMapPicker(true),
              onDestinationMapTap: () => _navigateToMapPicker(false),
              onPickupChanged: _onSearchInputChanged,
              onDestinationChanged: _onSearchInputChanged,
              onPickupFocused: () {
                setState(() => _isSearchingPickup = true);
                ref
                    .read(locationProvider.notifier)
                    .searchPlaces(_pickupController.text);
              },
              onDestinationFocused: () {
                setState(() => _isSearchingPickup = false);
                ref
                    .read(locationProvider.notifier)
                    .searchPlaces(_destinationController.text);
              },
            ),
          ),

          const SizedBox(height: 4),

          // Suggestion block results rendering segment
          Expanded(
            child: Container(
              color: Colors.white,
              child: Builder(
                builder: (_) {
                  if (currentActiveText.trim().isEmpty) {
                    return const EmptySearchWidget();
                  }

                  if (location.isLoading) {
                    return const LoadingWidget();
                  }

                  if (location.searchResults.isEmpty) {
                    return const EmptySearchWidget();
                  }

                  return ListView.separated(
                    itemCount: location.searchResults.length,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    separatorBuilder: (_, __) => Divider(
                      color: Colors.grey.shade100,
                      height: 1,
                      indent: 56,
                    ),
                    itemBuilder: (_, index) {
                      final place = location.searchResults[index];
                      return PlaceTile(
                        place: place,
                        onTap: () => _selectPlace(place),
                      );
                    },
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
