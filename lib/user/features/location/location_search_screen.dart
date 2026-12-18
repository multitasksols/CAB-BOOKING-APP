import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../booking_form/booking_form_screen.dart';
import '../home/home_provider.dart';
import '../services/service_screen.dart';
import '../services/service_provider.dart'; // CRITICAL FIX: Import serviceProvider!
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
  final bool isSelectionOnly;

  const LocationSearchScreen({
    super.key,
    required this.isPickup,
    required this.serviceIndex,
    required this.serviceName,
    required this.serviceSubtitle,
    this.isSelectionOnly = false,
  });

  @override
  ConsumerState<LocationSearchScreen> createState() =>
      _LocationSearchScreenState();
}

class _LocationSearchScreenState extends ConsumerState<LocationSearchScreen> {
  late final TextEditingController _pickupController;
  late final TextEditingController _destinationController;
  bool _isSearchingPickup = false;

  // Courier deliveries can be to/from any city worldwide, so we disable the
  // Pakistan-only restriction and the current-location bias used by the
  // local ride flow. This lets typing a city name (e.g. "Washington")
  // return that city instead of only local addresses.
  bool get _isCourier => widget.serviceName.toLowerCase() == 'courier';

  @override
  void initState() {
    super.initState();
    _pickupController = TextEditingController();
    _destinationController = TextEditingController();
    _isSearchingPickup = widget.isPickup;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final homeState = ref.read(homeProvider);

      _pickupController.text = homeState.pickup;
      _destinationController.text = homeState.destination;

      if (ref.read(locationProvider).currentPosition == null) {
        await ref.read(locationProvider.notifier).getCurrentLocation();
      }

      if (_isSearchingPickup && _pickupController.text.isNotEmpty) {
        ref
            .read(locationProvider.notifier)
            .searchPlaces(
              _pickupController.text,
              biasToCurrentLocation: !_isCourier,
              countryCode: 'pk',
              includeDistrict: _isCourier,
            );
      } else if (!_isSearchingPickup &&
          _destinationController.text.isNotEmpty) {
        ref
            .read(locationProvider.notifier)
            .searchPlaces(
              _destinationController.text,
              biasToCurrentLocation: !_isCourier,
              countryCode: 'pk',
              includeDistrict: _isCourier,
            );
      }

      if (homeState.pickup.isEmpty) {
        final place = ref.read(locationProvider).selectedPlace;
        if (place != null) {
          setState(() {
            _pickupController.text = place.name;
          });
          await ref
              .read(homeProvider.notifier)
              .updatePickup(
                address: place.name,
                location: LatLng(place.latitude, place.longitude),
              );
          ref
              .read(locationProvider.notifier)
              .searchPlaces(
                place.name,
                biasToCurrentLocation: !_isCourier,
                countryCode: 'pk',
                includeDistrict: _isCourier,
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
    ref
        .read(locationProvider.notifier)
        .searchPlaces(
          query,
          biasToCurrentLocation: !_isCourier,
          countryCode: 'pk',
          includeDistrict: _isCourier,
        );
  }

  Future<void> _navigateToMapPicker(bool pickingPickup) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(
          isPickup: pickingPickup,
          serviceIndex: widget.serviceIndex,
          serviceName: widget.serviceName,
          serviceSubtitle: widget.serviceSubtitle,
          isSelectionOnly: widget.isSelectionOnly,
        ),
      ),
    );
    
    if (result != null && widget.isSelectionOnly) {
      if (!mounted) return;
      Navigator.pop(context, result);
    }
  }

  Future<void> _selectPlace(PlaceModel place) async {
    final notifier = ref.read(locationProvider.notifier);
    final isCourier = widget.serviceName.toLowerCase() == 'courier';

    // Get complete place details (including raw lat/lng from search selection)
    final PlaceModel? fullPlace = await notifier.getPlaceDetails(place.placeId);

    if (fullPlace == null) return;

    final homeNotifier = ref.read(homeProvider.notifier);

    if (_isSearchingPickup) {
      _pickupController.text = fullPlace.name;

      await homeNotifier.updatePickup(
        address: fullPlace.name,
        location: LatLng(fullPlace.latitude, fullPlace.longitude),
      );

      setState(() {
        _isSearchingPickup = false;
      });

      if (widget.isSelectionOnly) {
        if (!mounted) return;
        Navigator.pop(context, fullPlace.name);
        return;
      }

      ref
          .read(locationProvider.notifier)
          .searchPlaces(
            _destinationController.text,
            biasToCurrentLocation: !_isCourier,
            countryCode: 'pk',
          );
      return;
    }

    // Setting up Destination
    _destinationController.text = fullPlace.name;

    await homeNotifier.updateDestination(
      address: fullPlace.name,
      location: LatLng(fullPlace.latitude, fullPlace.longitude),
    );

    if (widget.isSelectionOnly) {
      if (!mounted) return;
      Navigator.pop(context, fullPlace.name);
      return;
    }

    // Grab updated locations out of home provider state
    final homeState = ref.read(homeProvider);

    if (!mounted) return;

    final pickupLatLng =
        homeState.pickupLocation ?? const LatLng(31.5204, 74.3587);
    final destinationLatLng =
        homeState.destinationLocation ??
        LatLng(fullPlace.latitude, fullPlace.longitude);

    ref
        .read(serviceProvider.notifier)
        .initialize(
          serviceName: widget.serviceName,
          pickup: homeState.pickup,
          destination: homeState.destination,
          pickupLatLng: pickupLatLng,
          destinationLatLng: destinationLatLng,
        );

    if (isCourier) {
      await _handleCourierFareEstimationAndNavigate(
        homeState: homeState,
        pickupLatLng: pickupLatLng,
        destinationLatLng: destinationLatLng,
      );
      return;
    }

    Navigator.pushReplacement(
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
    );
  }

  /// Courier skips ServiceScreen (the vehicle-list UI that normally
  /// triggers fare estimation) and jumps straight to BookingFormScreen,
  /// so fare estimation has to happen explicitly here — otherwise the
  /// form gets a hardcoded fare of 0. Per the backend docs, DELIVERY
  /// fare needs distance_km/duration_mins from a real route lookup.
  ///
  /// IMPORTANT: showDialog() pushes onto the ROOT navigator by default.
  /// We capture the dialog's own BuildContext (dialogContext) and use it
  /// — with rootNavigator: true — to close the dialog, instead of the
  /// screen's own `context`. Reusing the screen's context to pop can pop
  /// the wrong route on apps with nested navigators (bottom nav / shell
  /// routes), which both leaves the spinner stuck AND silently shrinks
  /// the navigation stack, causing the back button to exit the app.
  Future<void> _handleCourierFareEstimationAndNavigate({
    required dynamic homeState,
    required LatLng pickupLatLng,
    required LatLng destinationLatLng,
  }) async {
    final serviceNotifier = ref.read(serviceProvider.notifier);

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

    int courierFare = 0;
    try {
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
    } catch (e) {
      debugPrint('❌ Courier fare estimation failed: $e');
    } finally {
      // Always close the exact dialog route we opened, on the navigator
      // it was opened on — regardless of success, failure, or an
      // unexpected throw above.
      if (dialogContext != null) {
        final rootNavigator = Navigator.of(dialogContext!, rootNavigator: true);
        if (rootNavigator.canPop()) {
          rootNavigator.pop();
        }
      }
    }

    if (!mounted) return;

    if (courierFare == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Couldn't calculate the delivery fare — please check your connection and try again.",
          ),
        ),
      );
    }

    Navigator.pushReplacement(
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
                    .searchPlaces(
                      _pickupController.text,
                      biasToCurrentLocation: !_isCourier,
                      countryCode: 'pk',
                      includeDistrict: _isCourier,
                    );
              },
              onDestinationFocused: () {
                setState(() => _isSearchingPickup = false);
                ref
                    .read(locationProvider.notifier)
                    .searchPlaces(
                      _destinationController.text,
                      biasToCurrentLocation: !_isCourier,
                      countryCode: 'pk',
                      includeDistrict: _isCourier,
                    );
              },
            ),
          ),
          const SizedBox(height: 4),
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
                    separatorBuilder: (_, _) => Divider(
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
