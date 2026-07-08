import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'models/place_model.dart';

class LocationState {
  final bool isLoading;
  final List<PlaceModel> searchResults;
  final PlaceModel? selectedPlace;

  const LocationState({
    this.isLoading = false,
    this.searchResults = const [],
    this.selectedPlace,
  });

  LocationState copyWith({
    bool? isLoading,
    List<PlaceModel>? searchResults,
    PlaceModel? selectedPlace,
  }) {
    return LocationState(
      isLoading: isLoading ?? this.isLoading,
      searchResults: searchResults ?? this.searchResults,
      selectedPlace: selectedPlace ?? this.selectedPlace,
    );
  }
}

class LocationNotifier extends Notifier<LocationState> {
  final Dio _dio = Dio();

  StreamSubscription<Position>? _positionSubscription;

  @override
  LocationState build() {
    return const LocationState();
  }

  //========================
  // LIVE LOCATION UPDATES
  //========================

  Future<void> startLocationUpdates() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    _positionSubscription?.cancel();

    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 5,
          ),
        ).listen((position) async {
          await reverseGeocode(position.latitude, position.longitude);
        });
  }

  //========================
  // SEARCH PLACES
  //========================

  Future<void> searchPlaces(String query) async {
    if (query.trim().isEmpty) {
      state = state.copyWith(searchResults: []);
      return;
    }

    state = state.copyWith(isLoading: true);

    try {
      final response = await _dio.get(
        "https://nominatim.openstreetmap.org/search",
        queryParameters: {
          "q": query,
          "format": "jsonv2",
          "limit": 10,
          "addressdetails": 1,
        },
        options: Options(headers: {"User-Agent": "CabBookingApp/1.0"}),
      );

      final places = (response.data as List).map<PlaceModel>((e) {
        final address = e["address"] ?? {};

        final primary =
            e["name"] ??
            address["amenity"] ??
            address["shop"] ??
            address["building"] ??
            address["tourism"] ??
            address["road"] ??
            address["neighbourhood"] ??
            address["suburb"] ??
            address["village"] ??
            address["town"] ??
            address["city"] ??
            "";

        final city =
            address["city"] ??
            address["town"] ??
            address["village"] ??
            address["county"] ??
            "";

        final displayName = city.isNotEmpty && primary != city
            ? "$primary, $city"
            : primary;

        return PlaceModel(
          name: displayName,
          latitude: double.parse(e["lat"]),
          longitude: double.parse(e["lon"]),
        );
      }).toList();

      state = state.copyWith(isLoading: false, searchResults: places);
    } catch (e) {
      state = state.copyWith(isLoading: false, searchResults: []);
    }
  }

  //========================
  // CURRENT LOCATION
  //========================

  Future<void> getCurrentLocation() async {
    state = state.copyWith(isLoading: true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      state = state.copyWith(isLoading: false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      state = state.copyWith(isLoading: false);
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    await reverseGeocode(position.latitude, position.longitude);
  }

  //========================
  // REVERSE GEOCODE
  //========================

  Future<void> reverseGeocode(double lat, double lng) async {
    state = state.copyWith(isLoading: true);

    try {
      final response = await _dio.get(
        "https://nominatim.openstreetmap.org/reverse",
        queryParameters: {
          "lat": lat,
          "lon": lng,
          "format": "jsonv2",
          "addressdetails": 1,
        },
        options: Options(headers: {"User-Agent": "CabBookingApp/1.0"}),
      );

      final address = response.data["address"] ?? {};

      final primary =
          address["amenity"] ??
          address["building"] ??
          address["shop"] ??
          address["tourism"] ??
          address["road"] ??
          address["suburb"] ??
          address["neighbourhood"] ??
          address["village"] ??
          address["town"] ??
          address["city"] ??
          response.data["name"] ??
          "";

      final city =
          address["city"] ??
          address["town"] ??
          address["village"] ??
          address["county"] ??
          "";

      final displayName = city.isNotEmpty && primary != city
          ? "$primary, $city"
          : primary;

      state = state.copyWith(
        isLoading: false,
        selectedPlace: PlaceModel(
          name: displayName,
          latitude: lat,
          longitude: lng,
        ),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  //========================
  // SELECT PLACE
  //========================

  void selectPlace(PlaceModel place) {
    state = state.copyWith(selectedPlace: place);
  }
}

final locationProvider = NotifierProvider<LocationNotifier, LocationState>(
  LocationNotifier.new,
);
