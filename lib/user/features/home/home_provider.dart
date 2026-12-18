import 'package:cab_booking/user/features/location/recent_places/recent_place.dart';
import 'package:cab_booking/user/features/location/recent_places/recent_places_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class HomeState {
  final String pickup;
  final String destination;
  final LatLng? pickupLocation;
  final LatLng? destinationLocation;
  final List<LatLng> routePoints;
  final double? estimatedPrice;
  final String? estimatedDuration;

  const HomeState({
    required this.pickup,
    required this.destination,
    this.pickupLocation,
    this.destinationLocation,
    this.routePoints = const [],
    this.estimatedPrice,
    this.estimatedDuration,
  });

  HomeState copyWith({
    String? pickup,
    String? destination,
    LatLng? pickupLocation,
    LatLng? destinationLocation,
    List<LatLng>? routePoints,
    double? estimatedPrice,
    String? estimatedDuration,
  }) {
    return HomeState(
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      destinationLocation: destinationLocation ?? this.destinationLocation,
      routePoints: routePoints ?? this.routePoints,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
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
      _setStraightLineRoute(location, state.destinationLocation!);
    }
  }

  Future<void> updateDestination({
    required String address,
    required LatLng location,
  }) async {
    state = state.copyWith(destination: address, destinationLocation: location);

    await RecentPlacesService().addPlace(
      RecentPlace(title: address.split(',').first.trim(), address: address),
    );

    if (state.pickupLocation != null) {
      _setStraightLineRoute(state.pickupLocation!, location);
    }
  }

  /// NOTE: this used to call a backend endpoint that was never actually
  /// wired up (the URL was a literal "YOUR_BACKEND_URL_HERE" placeholder),
  /// which threw a DioException on every pickup/destination change. That
  /// call also duplicated work ServiceScreen/service_provider.dart already
  /// do correctly via Google Directions + POST /api/bookings/estimate-fare —
  /// and nothing in the app actually reads HomeState.routePoints or
  /// estimatedPrice/estimatedDuration (MapView only draws routePoints in
  /// MapMode.service, but ServiceScreen has its own separate GoogleMap/
  /// polyline built from serviceProvider, not homeProvider).
  ///
  /// This just sets a straight line between the two points as a lightweight
  /// visual placeholder — no network call, no more console errors. If you
  /// want home-screen-level route preview to use the real route, wire this
  /// to service_provider.dart's getRouteDetails() instead of a bespoke
  /// backend endpoint.
  void _setStraightLineRoute(LatLng start, LatLng end) {
    state = state.copyWith(routePoints: [start, end]);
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
}

final homeProvider = NotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
);
