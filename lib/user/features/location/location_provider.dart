import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:cab_booking/core/constants/google_api.dart';
import 'models/place_model.dart';

class LocationState {
  final bool isLoading;
  final List<PlaceModel> searchResults;
  final PlaceModel? selectedPlace;
  final Position? currentPosition;

  const LocationState({
    this.isLoading = false,
    this.searchResults = const [],
    this.selectedPlace,
    this.currentPosition,
  });

  LocationState copyWith({
    bool? isLoading,
    List<PlaceModel>? searchResults,
    PlaceModel? selectedPlace,
    Position? currentPosition,
  }) {
    return LocationState(
      isLoading: isLoading ?? this.isLoading,
      searchResults: searchResults ?? this.searchResults,
      selectedPlace: selectedPlace ?? this.selectedPlace,
      currentPosition: currentPosition ?? this.currentPosition,
    );
  }
}

class LocationNotifier extends Notifier<LocationState> {
  final Dio _dio = Dio();

  StreamSubscription<Position>? _positionSubscription;

  Timer? _searchDebounce;

  Timer? _reverseDebounce;

  CancelToken? _searchCancelToken;

  double? _lastReverseLat;

  double? _lastReverseLng;

  @override
  LocationState build() {
    ref.onDispose(() {
      _positionSubscription?.cancel();
      _searchDebounce?.cancel();
      _reverseDebounce?.cancel();
      _searchCancelToken?.cancel();
    });

    return const LocationState();
  } //==================================================
  // GOOGLE PLACES AUTOCOMPLETE
  //==================================================

  Future<void> searchPlaces(
    String query, {
    bool biasToCurrentLocation = true,
    String? countryCode = 'pk',
    bool includeDistrict = false,
  }) async {
    _searchDebounce?.cancel();

    if (query.trim().isEmpty) {
      state = state.copyWith(searchResults: [], isLoading: false);
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      _searchCancelToken?.cancel();

      _searchCancelToken = CancelToken();

      state = state.copyWith(isLoading: true);

      final params = {
        "input": query,
        "key": GoogleApi.apiKey,
        "language": "en",

        // Restrict to a country only when one is explicitly provided
        // (e.g. the default PK flow). When null, search worldwide so
        // that typing a foreign city name (e.g. "Washington") returns
        // that city instead of only local PK addresses.
        if (countryCode != null) "components": "country:$countryCode",

        // Only bias toward the current location when requested. When
        // disabled, results are not limited to a radius around the
        // user, allowing global city searches.
        if (biasToCurrentLocation && state.currentPosition != null)
          "location":
              "${state.currentPosition!.latitude},${state.currentPosition!.longitude}",

        if (biasToCurrentLocation && state.currentPosition != null)
          "radius": 50000,
      };

      debugPrint(
        "🔎 [autocomplete] input='$query' country=$countryCode "
        "bias=$biasToCurrentLocation params=$params",
      );

      try {
        final response = await _dio.get(
          "https://maps.googleapis.com/maps/api/place/autocomplete/json",
          cancelToken: _searchCancelToken,
          queryParameters: params,
        );

        if (response.statusCode != 200) {
          debugPrint(
            "🔎 [autocomplete] HTTP ${response.statusCode} for '$query'",
          );
          state = state.copyWith(isLoading: false, searchResults: []);
          return;
        }

        // Dio may return the body as a String if the content-type isn't
        // JSON. Normalize to a Map before reading predictions.
        final dynamic rawData = response.data;
        final Map<String, dynamic> data;
        if (rawData is Map<String, dynamic>) {
          data = rawData;
        } else if (rawData is String) {
          data = jsonDecode(rawData) as Map<String, dynamic>;
        } else {
          debugPrint("🔎 [autocomplete] unexpected body type for '$query'");
          state = state.copyWith(isLoading: false, searchResults: []);
          return;
        }

        final String status = data["status"]?.toString() ?? "UNKNOWN";
        debugPrint("🔎 [autocomplete] status=$status for '$query'");

        if (status != "OK") {
          debugPrint(
            "🔎 [autocomplete] non-OK status: ${data["error_message"]}",
          );
          state = state.copyWith(isLoading: false, searchResults: []);
          return;
        }

        final List predictions = data["predictions"] as List? ?? [];

        List<PlaceModel> places = predictions.map<PlaceModel>((item) {
          return PlaceModel(
            name: item["description"] ?? "",
            placeId: item["place_id"] ?? "",
            latitude: 0,
            longitude: 0,
          );
        }).toList();

        // For courier searches we want the result to read "City, District"
        // (e.g. "Lahore, Lahore District"). The autocomplete description only
        // contains "City, Pakistan", so we enrich city/locality predictions
        // with their administrative_area_level_2 (district) from Place Details.
        if (includeDistrict) {
          places = await _enrichWithDistrict(
            places,
            predictions,
            _searchCancelToken,
          );
        }

        state = state.copyWith(isLoading: false, searchResults: places);
      } on DioException catch (e) {
        if (CancelToken.isCancel(e)) {
          return;
        }

        debugPrint("Autocomplete Error: ${e.message}");

        state = state.copyWith(isLoading: false, searchResults: []);
      } catch (e) {
        debugPrint("Autocomplete Error: $e");

        state = state.copyWith(isLoading: false, searchResults: []);
      }
    });
  } //==================================================
  // DISTRICT ENRICHMENT (courier search)
  //==================================================

  /// Enriches city/locality predictions with their district
  /// (administrative_area_level_2) so the result reads "City, District".
  /// Only city/locality predictions are enriched; other types (routes,
  /// establishments, etc.) keep their original description. Failures are
  /// ignored and fall back to the original name so the list is never broken.
  Future<List<PlaceModel>> _enrichWithDistrict(
    List<PlaceModel> places,
    List predictions,
    CancelToken? cancelToken,
  ) async {
    final enriched = <PlaceModel>[];

    for (var i = 0; i < places.length; i++) {
      final place = places[i];
      final types = List<String>.from(predictions[i]["types"] ?? []);

      final isCity = types.contains("locality") ||
          types.contains("administrative_area_level_2") ||
          types.contains("administrative_area_level_3") ||
          types.contains("political");

      if (!isCity) {
        enriched.add(place);
        continue;
      }

      try {
        final response = await _dio.get(
          "https://maps.googleapis.com/maps/api/place/details/json",
          cancelToken: cancelToken,
          queryParameters: {
            "place_id": place.placeId,
            "fields": "address_components",
            "language": "en",
            "key": GoogleApi.apiKey,
          },
        );

        final result = response.data is Map<String, dynamic>
            ? response.data["result"]
            : null;

        if (result == null) {
          enriched.add(place);
          continue;
        }

        final components =
            (result["address_components"] as List<dynamic>?) ?? [];

        String? city;
        String? district;

        for (final component in components) {
          final cTypes = List<String>.from(component["types"]);
          final longName = component["long_name"] as String? ?? "";

          if (city == null && cTypes.contains("locality")) {
            city = longName;
          }
          if (district == null &&
              cTypes.contains("administrative_area_level_2")) {
            district = longName;
          }
        }

        if (city != null && district != null && district != city) {
          enriched.add(place.copyWith(name: "$city, $district"));
        } else {
          enriched.add(place);
        }
      } on DioException catch (e) {
        if (CancelToken.isCancel(e)) return enriched;
        enriched.add(place);
      } catch (_) {
        enriched.add(place);
      }
    }

    return enriched;
  }

  //==================================================
  // GOOGLE PLACE DETAILS
  //==================================================

  Future<PlaceModel?> getPlaceDetails(String placeId) async {
    try {
      state = state.copyWith(isLoading: true);

      final response = await _dio.get(
        "https://maps.googleapis.com/maps/api/place/details/json",
        queryParameters: {
          "place_id": placeId,
          "fields":
              "name,formatted_address,geometry,place_id,address_components",
          "language": "en",
          "key": GoogleApi.apiKey,
        },
      );

      if (response.statusCode != 200) {
        state = state.copyWith(isLoading: false);
        return null;
      }

      final result = response.data["result"];

      if (result == null) {
        state = state.copyWith(isLoading: false);
        return null;
      }

      final location = result["geometry"]["location"];

      final components = (result["address_components"] as List<dynamic>?) ?? [];

      String area = "";
      String city = "";

      for (final component in components) {
        final types = List<String>.from(component["types"]);

        if (area.isEmpty &&
            (types.contains("sublocality") ||
                types.contains("sublocality_level_1") ||
                types.contains("neighborhood"))) {
          area = component["long_name"];
        }

        if (city.isEmpty &&
            (types.contains("locality") ||
                types.contains("administrative_area_level_2"))) {
          city = component["long_name"];
        }
      }

      final businessName = result["name"] ?? "";
      final formattedAddress = result["formatted_address"] ?? "";

      String displayName;

      if (businessName.isNotEmpty) {
        if (area.isNotEmpty) {
          displayName = "$businessName, $area";
        } else if (city.isNotEmpty) {
          displayName = "$businessName, $city";
        } else {
          displayName = businessName;
        }
      } else {
        displayName = formattedAddress;
      }

      final place = PlaceModel(
        name: displayName,
        placeId: result["place_id"] ?? placeId,
        latitude: double.tryParse(location["lat"]?.toString() ?? "0") ?? 0.0,
        longitude: double.tryParse(location["lng"]?.toString() ?? "0") ?? 0.0,
      );

      state = state.copyWith(isLoading: false, selectedPlace: place);

      return place;
    } on DioException catch (e) {
      debugPrint("Place Details Error: ${e.message}");

      state = state.copyWith(isLoading: false);

      return null;
    } catch (e) {
      debugPrint("Place Details Error: $e");

      state = state.copyWith(isLoading: false);

      return null;
    }
  }

  Future<void> getCurrentLocation() async {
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

    // Try last known location first for fast UI setup
    final lastPosition = await Geolocator.getLastKnownPosition();
    if (lastPosition != null) {
      state = state.copyWith(currentPosition: lastPosition);
      reverseGeocode(lastPosition.latitude, lastPosition.longitude);
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    state = state.copyWith(currentPosition: position);

    await reverseGeocode(position.latitude, position.longitude);
  }

  Future<String?> getNearbyPlaceName(double lat, double lng) async {
    try {
      final response = await _dio.get(
        "https://maps.googleapis.com/maps/api/place/nearbysearch/json",
        queryParameters: {
          "location": "$lat,$lng",
          "radius": 30,
          "key": GoogleApi.apiKey,
        },
      );

      if (response.statusCode == 200) {
        final List results = response.data["results"] ?? [];

        if (results.isNotEmpty) {
          return results.first["name"];
        }
      }
    } catch (e) {
      debugPrint("Nearby Search Error: $e");
    }

    return null;
  }
  //==================================================
  // GOOGLE REVERSE GEOCODING
  //==================================================

  //==================================================
  // GOOGLE REVERSE GEOCODING (FIXED)
  //==================================================

  Future<void> reverseGeocode(double lat, double lng) async {
    // Ignore tiny camera movements
    if (_lastReverseLat != null &&
        (lat - _lastReverseLat!).abs() < 0.00008 &&
        (lng - _lastReverseLng!).abs() < 0.00008) {
      return;
    }

    _lastReverseLat = lat;
    _lastReverseLng = lng;

    _reverseDebounce?.cancel();

    _reverseDebounce = Timer(const Duration(milliseconds: 500), () async {
      state = state.copyWith(isLoading: true);

      // 1. Fetch the nearby popular place name via Places API first
      final String? nearbyPlace = await getNearbyPlaceName(lat, lng);

      try {
        final response = await _dio.get(
          "https://maps.googleapis.com/maps/api/geocode/json",
          queryParameters: {
            "latlng": "$lat,$lng",
            "language": "en",
            "key": GoogleApi.apiKey,
          },
        );

        if (response.statusCode != 200) {
          state = state.copyWith(isLoading: false);
          return;
        }

        final List results = response.data["results"] ?? [];

        if (results.isEmpty) {
          state = state.copyWith(isLoading: false);
          return;
        }

        // 2. Look through the results array to find a specific establishment/POI result.
        // Google geocoding returns multiple results from highest precision to lowest.
        var bestResult = results.first;
        for (final res in results) {
          final types = List<String>.from(res["types"] ?? []);
          if (types.contains("establishment") ||
              types.contains("point_of_interest") ||
              types.contains("premise")) {
            bestResult = res;
            break; // Found a precise landmark layout match!
          }
        }

        final components = bestResult["address_components"] as List<dynamic>;

        String poiName = "";
        String streetNumber = "";
        String road = "";
        String area = "";
        String city = "";

        for (final component in components) {
          final types = List<String>.from(component["types"]);
          final longName = component["long_name"] as String;

          if (types.contains("establishment") ||
              types.contains("point_of_interest") ||
              types.contains("premise")) {
            poiName = longName;
          } else if (types.contains("street_number")) {
            streetNumber = longName;
          } else if (types.contains("route")) {
            road = longName;
          } else if (types.contains("sublocality") ||
              types.contains("sublocality_level_1") ||
              types.contains("neighborhood")) {
            area = longName;
          } else if (types.contains("locality") ||
              types.contains("administrative_area_level_2")) {
            city = longName;
          }
        }

        // 3. Resolve the best name variant
        String finalPoI = "";
        if (nearbyPlace != null && nearbyPlace.isNotEmpty) {
          finalPoI = nearbyPlace;
        } else if (poiName.isNotEmpty) {
          finalPoI = poiName;
        }

        // 4. Construct a neat string array: [Landmark/Street, Sector/Area, City]
        List<String> addressParts = [];

        if (finalPoI.isNotEmpty) {
          addressParts.add(finalPoI);
        } else if (streetNumber.isNotEmpty && road.isNotEmpty) {
          addressParts.add("$streetNumber, $road");
        } else if (road.isNotEmpty) {
          addressParts.add(road);
        }

        if (area.isNotEmpty) {
          // Prevent displaying "Emporium Mall, Emporium Mall" if both match
          if (!finalPoI.toLowerCase().contains(area.toLowerCase())) {
            addressParts.add(area);
          }
        }

        if (city.isNotEmpty) {
          addressParts.add(city);
        }

        // If your broken down array is empty, default safely to Google's pre-formatted string
        String displayName = addressParts.isNotEmpty
            ? addressParts.join(", ")
            : (bestResult["formatted_address"] ?? "Selected Location");

        state = state.copyWith(
          isLoading: false,
          selectedPlace: PlaceModel(
            name: displayName,
            placeId: bestResult["place_id"] ?? "",
            latitude: lat,
            longitude: lng,
          ),
        );
      } catch (e) {
        debugPrint("Reverse Geocode Error: $e");
        state = state.copyWith(isLoading: false);
      }
    });
  } //==================================================
  // LIVE LOCATION UPDATES
  //==================================================

  Future<void> startLocationUpdates() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) return;

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    await _positionSubscription?.cancel();

    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10,
          ),
        ).listen((position) {
          state = state.copyWith(currentPosition: position);

          // Only update device location.
          // DO NOT call reverseGeocode() continuously.
        });
  }
}

final locationProvider = NotifierProvider<LocationNotifier, LocationState>(
  LocationNotifier.new,
);
