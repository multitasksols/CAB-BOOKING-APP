import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/core/constants/dio_client.dart';
import '../models/ride_request_model.dart';

final rideRequestServiceProvider = Provider<RideRequestService>((ref) {
  final dio = ref.read(dioProvider);
  return RideRequestService(dio);
});

class RideRequestService {
  final Dio _dio;

  RideRequestService(this._dio);

  /// Fetch all available pending rides for drivers
  /// Endpoint: GET /bookings/all?page=1&limit=20
  Future<List<RideRequestModel>> getAvailableRides({int page = 1, int limit = 20}) async {
    try {
      final response = await _dio.get('/bookings/all', queryParameters: {
        'page': page,
        'limit': limit,
      });

      final dynamic rawData = response.data is Map ? response.data['data'] : response.data;
      final List<dynamic> list = rawData is List ? rawData : [];
      return list
          .map((json) => RideRequestModel.fromJson(json as Map<String, dynamic>))
          .where((ride) => ride.status.toUpperCase() == 'PENDING')
          .toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e, "Failed to load available rides"));
    }
  }

  /// Accept an incoming ride request
  /// Endpoint: PUT /bookings/:id/status
  /// Payload: {"status": "ASSIGNED", "driver_id": "your-driver-uuid"}
  Future<Map<String, dynamic>> acceptRideRequest(String bookingId, {String? driverId}) async {
    try {
      final response = await _dio.put(
        '/bookings/$bookingId/status',
        data: {
          'status': 'ASSIGNED',
          'driver_id': driverId ?? 'driver-current-id',
        },
      );
      return response.data["data"] ?? response.data;
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e, "Failed to accept ride request"));
    }
  }

  /// Decline an incoming ride request
  /// Endpoint: PUT /bookings/:id/status
  Future<void> declineRideRequest(String bookingId, {String? reason}) async {
    try {
      await _dio.put(
        '/bookings/$bookingId/status',
        data: {
          'status': 'CANCELLED',
          'reason': reason ?? 'Driver declined',
        },
      );
    } on DioException {
      // Ignore or log decline exception
    }
  }

  String _getErrorMessage(DioException e, String defaultMsg) {
    if (e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map) {
        return data["message"]?.toString() ?? defaultMsg;
      }
      return data.toString();
    }
    return e.message ?? defaultMsg;
  }
}
