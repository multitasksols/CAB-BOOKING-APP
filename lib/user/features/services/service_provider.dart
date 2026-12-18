import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:cab_booking/core/constants/google_api.dart';
import 'package:cab_booking/user/features/auth/network/api_client.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart'; // adjust path if needed

class BackendVehicle {
  final String id;
  final String serviceType;
  final String make;
  final String model;
  final String plateNumber;
  final int capacity;
  final String status;
  final List<dynamic> childRestraints;

  final double baseFare;
  final double perKmRate;
  final String? imageUrl;

  const BackendVehicle({
    required this.id,
    required this.serviceType,
    required this.make,
    required this.model,
    required this.plateNumber,
    required this.capacity,
    required this.status,
    required this.childRestraints,
    required this.baseFare,
    required this.perKmRate,
    this.imageUrl,
  });

  factory BackendVehicle.fromJson(Map<String, dynamic> json) {
    return BackendVehicle(
      id: json["_id"] ?? json["id"] ?? "",
      serviceType: json["service_type"] ?? "",
      make: json["make"] ?? "",
      model: json["model"] ?? "",
      plateNumber: json["plate_number"] ?? "",
      capacity: json["capacity"] ?? 4,
      status: json["status"] ?? "",
      childRestraints: json["child_restraints"] ?? [],
      baseFare: double.tryParse(json["base_fare"]?.toString() ?? "0") ?? 0.0,
      perKmRate: double.tryParse(json["per_km_rate"]?.toString() ?? "0") ?? 0.0,
      imageUrl: json["image_url"],
    );
  }
}

/// Result of a Directions API lookup: the polyline to draw plus the
/// distance/duration figures the backend's estimate-fare endpoint needs.
class RouteDetails {
  final List<LatLng> polylinePoints;
  final double distanceKm;
  final int durationMins;

  const RouteDetails({
    required this.polylinePoints,
    required this.distanceKm,
    required this.durationMins,
  });
}

class ServiceState {
  final String serviceName;
  final String pickup;
  final String destination;
  final LatLng? pickupLatLng;
  final LatLng? destinationLatLng;
  final int selectedVehicle;
  final List<BackendVehicle> backendVehicles;
  final bool isLoadingVehicles;

  final Map<String, double> fareEstimates;
  final bool isLoadingFares;

  const ServiceState({
    required this.serviceName,
    required this.pickup,
    required this.destination,
    this.pickupLatLng,
    this.destinationLatLng,
    required this.selectedVehicle,
    required this.backendVehicles,
    required this.isLoadingVehicles,
    this.fareEstimates = const {},
    this.isLoadingFares = false,
  });

  ServiceState copyWith({
    String? serviceName,
    String? pickup,
    String? destination,
    LatLng? pickupLatLng,
    LatLng? destinationLatLng,
    int? selectedVehicle,
    List<BackendVehicle>? backendVehicles,
    bool? isLoadingVehicles,
    Map<String, double>? fareEstimates,
    bool? isLoadingFares,
  }) {
    return ServiceState(
      serviceName: serviceName ?? this.serviceName,
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      pickupLatLng: pickupLatLng ?? this.pickupLatLng,
      destinationLatLng: destinationLatLng ?? this.destinationLatLng,
      selectedVehicle: selectedVehicle ?? this.selectedVehicle,
      backendVehicles: backendVehicles ?? this.backendVehicles,
      isLoadingVehicles: isLoadingVehicles ?? this.isLoadingVehicles,
      fareEstimates: fareEstimates ?? this.fareEstimates,
      isLoadingFares: isLoadingFares ?? this.isLoadingFares,
    );
  }
}

int resolveDisplayFare({
  required int incomingFare,
  required ServiceState serviceState,
  required BackendVehicle? vehicle,
}) {
  if (incomingFare > 0) {
    return incomingFare;
  }

  if (vehicle == null) {
    return 0;
  }

  final backendFare = serviceState.fareEstimates[vehicle.id];
  if (backendFare != null) {
    return backendFare.round();
  }

  return (vehicle.baseFare * 50).toInt();
}

class ServiceNotifier extends Notifier<ServiceState> {
  Dio get _dio => ref.read(apiClientProvider).dio;

  @override
  ServiceState build() {
    return const ServiceState(
      serviceName: '',
      pickup: '',
      destination: '',
      selectedVehicle: 0,
      backendVehicles: [],
      isLoadingVehicles: false,
      fareEstimates: {},
      isLoadingFares: false,
    );
  }

  Map<String, String> _authHeaders() {
    final token = ref.read(authProvider).token;
    if (token == null || token.isEmpty) return {};
    return {'Authorization': 'Bearer $token'};
  }

  void initialize({
    required String serviceName,
    required String pickup,
    required String destination,
    LatLng? pickupLatLng,
    LatLng? destinationLatLng,
  }) {
    state = state.copyWith(
      serviceName: serviceName,
      pickup: pickup,
      destination: destination,
      pickupLatLng: pickupLatLng,
      destinationLatLng: destinationLatLng,
      selectedVehicle: 0,
    );
  }

  void selectVehicle(int index) {
    state = state.copyWith(selectedVehicle: index);
  }

  Future<void> fetchBackendVehicles() async {
    state = state.copyWith(isLoadingVehicles: true);

    try {
      debugPrint("📤 Sending request to backend...");

      final response = await _dio.get(
        'https://sydneysilvertaxicabs.com.au/api/vehicles',
        options: Options(headers: _authHeaders()),
      );

      debugPrint("✅ Status Code: ${response.statusCode}");

      if (response.statusCode == 200 && response.data != null) {
        final List dataList = response.data;
        debugPrint("✅ Total Vehicles: ${dataList.length}");

        final loadedVehicles = dataList
            .map((item) => BackendVehicle.fromJson(item))
            .toList();

        state = state.copyWith(
          backendVehicles: loadedVehicles,
          isLoadingVehicles: false,
          isLoadingFares: true, // block premature fare init in the UI
        );
      } else {
        debugPrint("❌ Empty response");
        state = state.copyWith(isLoadingVehicles: false);
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Error: $e");
      debugPrint("$stackTrace");
      state = state.copyWith(isLoadingVehicles: false);
    }
  }

  /// Calls Google Directions API ONCE for the whole trip and returns both
  /// the polyline to draw AND the distance/duration figures the backend
  /// needs for fare estimation — so we don't hit Directions repeatedly.
  Future<RouteDetails?> getRouteDetails(
    LatLng origin,
    LatLng destination,
  ) async {
    try {
      final response = await _dio.get(
        "https://maps.googleapis.com/maps/api/directions/json",
        queryParameters: {
          "origin": "${origin.latitude},${origin.longitude}",
          "destination": "${destination.latitude},${destination.longitude}",
          "key": GoogleApi.apiKey,
          "alternatives": "true",
        },
      );

      if (response.statusCode == 200 && response.data["routes"] != null) {
        final List routes = response.data["routes"];
        if (routes.isNotEmpty) {
          dynamic shortestRoute = routes[0];
          int shortestDistance = routes[0]["legs"][0]["distance"]["value"];

          for (int i = 1; i < routes.length; i++) {
            final int currentRouteDistance =
                routes[i]["legs"][0]["distance"]["value"];
            if (currentRouteDistance < shortestDistance) {
              shortestDistance = currentRouteDistance;
              shortestRoute = routes[i];
            }
          }

          final leg = shortestRoute["legs"][0];
          final double distanceKm =
              (leg["distance"]["value"] as num).toDouble() / 1000.0;
          final int durationMins =
              ((leg["duration"]["value"] as num).toDouble() / 60.0).round();

          String encodedPolyline = shortestRoute["overview_polyline"]["points"];
          List<PointLatLng> decodedPoints = PolylinePoints.decodePolyline(
            encodedPolyline,
          );

          final polylinePoints = decodedPoints
              .map((p) => LatLng(p.latitude, p.longitude))
              .toList();

          return RouteDetails(
            polylinePoints: polylinePoints,
            distanceKm: distanceKm,
            durationMins: durationMins,
          );
        }
      }
    } catch (e) {
      debugPrint("Directions API Error: $e");
    }
    return null;
  }

  double? _extractEstimatedFare(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      final candidates = [
        responseData['estimated_fare'],
        responseData['fare_estimate'],
        responseData['fare'],
        responseData['amount'],
        responseData['price'],
        responseData['estimate'],
      ];

      for (final candidate in candidates) {
        final parsed = convertToDouble(candidate);
        if (parsed != null) return parsed;
      }

      if (responseData['data'] is Map) {
        final nested = responseData['data'] as Map;
        for (final candidate in [
          nested['estimated_fare'],
          nested['fare_estimate'],
          nested['fare'],
          nested['amount'],
          nested['price'],
          nested['estimate'],
        ]) {
          final parsed = convertToDouble(candidate);
          if (parsed != null) return parsed;
        }
      }
    }

    return null;
  }

  double? convertToDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Fetches a fare estimate for a single, explicit service_type — used by
  /// flows (like courier/delivery) that don't go through the vehicle-list
  /// UI in ServiceScreen and so never call fetchFareEstimates below. Uses
  /// the same tolerant _extractEstimatedFare parsing as fetchFareEstimates
  /// so it isn't brittle to the exact response key name.
  Future<double?> estimateFareForServiceType({
    required String serviceType,
    required double distanceKm,
    required int durationMins,
  }) async {
    final authHeaders = _authHeaders();

    final payload = {
      'service_type': serviceType,
      'distance_km': double.parse(distanceKm.toStringAsFixed(2)),
      'duration_mins': durationMins.toInt(),
      'scheduled_time': null,
    };

    debugPrint('📤 [fare] request for $serviceType: $payload');

    try {
      final response = await _dio.post(
        'https://sydneysilvertaxicabs.com.au/api/bookings/estimate-fare',
        data: payload,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            ...authHeaders,
          },
        ),
      );

      debugPrint(
        '📥 [fare] response for $serviceType status=${response.statusCode} body=${response.data}',
      );

      if (response.statusCode == 200 && response.data != null) {
        final fare = _extractEstimatedFare(response.data);
        if (fare != null) {
          debugPrint('✅ [fare] resolved $serviceType => $fare');
          return fare;
        }
        debugPrint(
          '⚠️ [fare] no supported fare key found for $serviceType; '
          'keys=${response.data is Map ? (response.data as Map).keys.toList() : response.data}',
        );
      }
      return null;
    } on DioException catch (e) {
      debugPrint(
        '❌ ${e.response?.statusCode} estimating fare for $serviceType — '
        'Response body: ${e.response?.data}',
      );
      return null;
    } catch (e) {
      debugPrint('❌ Error estimating fare for $serviceType: $e');
      return null;
    }
  }

  /// Fetches a live fare estimate per vehicle using the backend's actual
  /// contract: { service_type, distance_km, duration_mins, scheduled_time }.
  /// distanceKm/durationMins should come from a single Directions API call
  /// (see getRouteDetails) — NOT recalculated per vehicle.
  Future<void> fetchFareEstimates({
    required double distanceKm,
    required int durationMins,
  }) async {
    if (state.backendVehicles.isEmpty) {
      state = state.copyWith(isLoadingFares: false);
      return;
    }

    state = state.copyWith(isLoadingFares: true);

    final authHeaders = _authHeaders();
    if (authHeaders.isEmpty) {
      debugPrint(
        '⚠️ No auth token found when fetching fares — requests will likely fail.',
      );
    }

    Future<MapEntry<String, double>?> fetchOne(BackendVehicle vehicle) async {
      // 🎯 FIX: Provide a current timestamp string instead of a strict null value
      // 🎯 Force format the numbers to exact data types expected by schemas
      final payload = {
        'service_type': vehicle.serviceType.toString().trim(),
        'distance_km': double.parse(
          distanceKm.toStringAsFixed(2),
        ), // 🚀 Rounds 9.687 to 9.69 double
        'duration_mins': durationMins
            .toInt(), // 🚀 Assures it goes as a strict integer
        'scheduled_time': null, // 🚀 Keeps your documented null format
      };

      debugPrint('📤 [fare] request for ${vehicle.id}: $payload');

      try {
        final response = await _dio.post(
          'https://sydneysilvertaxicabs.com.au/api/bookings/estimate-fare',
          data: payload,
          options: Options(
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              ...authHeaders, // Merges your bearer authorization map securely
            },
          ),
        );

        debugPrint(
          '📥 [fare] response for ${vehicle.id} status=${response.statusCode} body=${response.data}',
        );

        if (response.statusCode == 200 && response.data != null) {
          final fare = _extractEstimatedFare(response.data);

          if (fare != null) {
            debugPrint('✅ [fare] resolved ${vehicle.id} => $fare');
            return MapEntry(vehicle.id, fare);
          } else {
            debugPrint(
              '⚠️ [fare] no supported fare key found for ${vehicle.id}; keys=${response.data is Map ? (response.data as Map).keys.toList() : response.data}',
            );
          }
        }
        return null;
      } on DioException catch (e) {
        debugPrint(
          '❌ ${e.response?.statusCode} for ${vehicle.id} — '
          'Response body: ${e.response?.data}',
        );
        return null;
      } catch (e) {
        debugPrint('❌ Error fetching fare for ${vehicle.id}: $e');
        return null;
      }
    }

    final results = await Future.wait(state.backendVehicles.map(fetchOne));

    final Map<String, double> updatedFares = {
      for (final entry in results)
        if (entry != null) entry.key: entry.value,
    };

    debugPrint('✅ Fare estimates resolved: $updatedFares');

    state = state.copyWith(fareEstimates: updatedFares, isLoadingFares: false);
  }
}

final serviceProvider = NotifierProvider<ServiceNotifier, ServiceState>(
  ServiceNotifier.new,
);
