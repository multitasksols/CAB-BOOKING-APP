import 'package:cab_booking/user/features/location/recent_places/recent_place.dart';
import 'package:cab_booking/user/features/location/recent_places/recent_places_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class HomeState {
  final String pickup;
  final String destination;
  final LatLng? pickupLocation;
  final LatLng? destinationLocation;
  final List<LatLng> routePoints;

  const HomeState({
    required this.pickup,
    required this.destination,
    this.pickupLocation,
    this.destinationLocation,
    this.routePoints = const [],
  });

  HomeState copyWith({
    String? pickup,
    String? destination,
    LatLng? pickupLocation,
    LatLng? destinationLocation,
    List<LatLng>? routePoints,
  }) {
    return HomeState(
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      destinationLocation: destinationLocation ?? this.destinationLocation,
      routePoints: routePoints ?? this.routePoints,
    );
  }
}

class HomeNotifier extends Notifier<HomeState> {
  final Dio _dio = Dio();

  @override
  HomeState build() {
    return const HomeState(pickup: "", destination: "");
  }

  Future<void> updatePickup({
    required String address,
    required LatLng location,
  }) async {
    state = state.copyWith(pickup: address, pickupLocation: location);

    if (state.destinationLocation != null) {
      final route = await fetchRoute(location, state.destinationLocation!);

      state = state.copyWith(routePoints: route);
    }
  }

  Future<void> updateDestination({
    required String address,
    required LatLng location,
  }) async {
    state = state.copyWith(destination: address, destinationLocation: location);

    // Save only the last 2 destinations
    await RecentPlacesService().addPlace(
      RecentPlace(title: address.split(',').first.trim(), address: address),
    );

    if (state.pickupLocation != null) {
      final route = await fetchRoute(state.pickupLocation!, location);

      state = state.copyWith(routePoints: route);
    }
  }

  void setPickupLocation(LatLng value) {
    state = state.copyWith(pickupLocation: value);
  }

  void setDestinationLocation(LatLng value) {
    state = state.copyWith(destinationLocation: value);
  }

  void setRoute(List<LatLng> points) {
    state = state.copyWith(routePoints: points);
  }

  Future<List<LatLng>> fetchRoute(LatLng start, LatLng end) async {
    try {
      final url =
          "https://router.project-osrm.org/route/v1/driving/"
          "${start.longitude},${start.latitude};"
          "${end.longitude},${end.latitude}";

      final response = await _dio.get(
        url,
        queryParameters: {"overview": "full", "geometries": "geojson"},
      );

      final routes = response.data["routes"];

      if (routes == null || routes.isEmpty) {
        return [];
      }

      final coordinates = routes[0]["geometry"]["coordinates"] as List;

      return coordinates.map<LatLng>((point) {
        return LatLng(
          (point[1] as num).toDouble(),
          (point[0] as num).toDouble(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }
}

final homeProvider = NotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
);
