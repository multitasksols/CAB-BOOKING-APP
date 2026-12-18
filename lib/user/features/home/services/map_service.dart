import 'package:cab_booking/core/constants/api_constants.dart';
import 'package:cab_booking/core/constants/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

final mapServiceProvider = Provider<MapService>((ref) {
  return MapService(ref.read(dioProvider));
});

class MapService {
  final Dio _dio;

  MapService(this._dio);

  /// Fetches a driving route from the backend (Google Directions proxy).
  Future<List<LatLng>> getDirections(LatLng origin, LatLng destination) async {
    try {
      final response = await _dio.get(
        ApiConstants.mapsDirections,
        queryParameters: {
          "origin_lat": origin.latitude,
          "origin_lng": origin.longitude,
          "destination_lat": destination.latitude,
          "destination_lng": destination.longitude,
        },
      );

      return _parseRoutePoints(response.data);
    } on DioException {
      return [];
    } catch (_) {
      return [];
    }
  }

  List<LatLng> _parseRoutePoints(dynamic payload) {
    final data = payload is Map ? (payload["data"] ?? payload) : payload;

    if (data is! Map) return [];

    final encoded = data["encoded_polyline"] ?? data["polyline"];
    if (encoded is String && encoded.isNotEmpty) {
      return _decodeEncodedPolyline(encoded);
    }

    final points = data["points"];
    if (points is List) {
      return points
          .map<LatLng>((point) {
            if (point is Map) {
              return LatLng(
                _toDouble(point["lat"] ?? point["latitude"]),
                _toDouble(point["lng"] ?? point["longitude"]),
              );
            }
            return const LatLng(0, 0);
          })
          .where((point) => point.latitude != 0 || point.longitude != 0)
          .toList();
    }

    final routes = data["routes"];
    if (routes is List && routes.isNotEmpty) {
      final route = routes.first;
      if (route is Map) {
        final overview = route["overview_polyline"];
        if (overview is Map && overview["points"] is String) {
          return _decodeEncodedPolyline(overview["points"] as String);
        }
      }
    }

    return [];
  }

  List<LatLng> _decodeEncodedPolyline(String encoded) {
    return PolylinePoints.decodePolyline(
      encoded,
    ).map((point) => LatLng(point.latitude, point.longitude)).toList();
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? "") ?? 0;
  }
}
