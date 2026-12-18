import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/core/constants/dio_client.dart';
import '../models/active_ride_model.dart';

final activeRideServiceProvider = Provider<ActiveRideService>((ref) {
  final dio = ref.read(dioProvider);
  return ActiveRideService(dio);
});

class ActiveRideService {
  final Dio _dio;

  ActiveRideService(this._dio);

  /// Fetch active ride details
  Future<ActiveRideModel?> getActiveRide(String bookingId) async {
    try {
      final response = await _dio.get('/bookings/$bookingId');
      final data = response.data["data"] ?? response.data;
      if (data != null) {
        return ActiveRideModel.fromJson(data);
      }
      return null;
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e, "Failed to load ride details"));
    }
  }

  /// Internal helper to update booking status with fallbacks for PUT and PATCH
  Future<Map<String, dynamic>> _updateBookingStatus(
    String bookingId,
    String status, {
    String? driverId,
    String? reason,
  }) async {
    final payload = <String, dynamic>{
      'status': status,
      if (driverId != null && driverId.isNotEmpty) 'driver_id': driverId,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    };

    debugPrint('📤 [ActiveRideService] Updating status for booking $bookingId -> $status');

    try {
      final response = await _dio.put(
        '/bookings/$bookingId/status',
        data: payload,
      );
      debugPrint('✅ [ActiveRideService] Status updated ($status): ${response.statusCode}');
      return (response.data is Map && response.data["data"] != null)
          ? response.data["data"]
          : (response.data is Map ? Map<String, dynamic>.from(response.data) : {});
    } on DioException catch (e) {
      debugPrint('⚠️ [ActiveRideService] PUT /bookings/$bookingId/status failed (${e.response?.statusCode}). Trying PATCH fallback...');
      try {
        final patchResponse = await _dio.patch(
          '/bookings/$bookingId/status',
          data: payload,
        );
        debugPrint('✅ [ActiveRideService] Status PATCH succeeded ($status)');
        return (patchResponse.data is Map && patchResponse.data["data"] != null)
            ? patchResponse.data["data"]
            : (patchResponse.data is Map ? Map<String, dynamic>.from(patchResponse.data) : {});
      } on DioException catch (patchErr) {
        debugPrint('⚠️ [ActiveRideService] PATCH status failed: ${patchErr.message}');
        try {
          // Alternative fallback: PUT /bookings/$bookingId
          final altResponse = await _dio.put(
            '/bookings/$bookingId',
            data: payload,
          );
          debugPrint('✅ [ActiveRideService] Direct PUT /bookings/$bookingId succeeded ($status)');
          return (altResponse.data is Map && altResponse.data["data"] != null)
              ? altResponse.data["data"]
              : (altResponse.data is Map ? Map<String, dynamic>.from(altResponse.data) : {});
        } on DioException catch (_) {
          throw Exception(_getErrorMessage(e, "Failed to update status to $status"));
        }
      }
    }
  }

  /// Mark driver as en route to pickup
  Future<void> markEnRoute(String bookingId, {String? driverId}) async {
    await _updateBookingStatus(bookingId, 'EN_ROUTE', driverId: driverId);
  }

  /// Mark driver as arrived at pickup location
  Future<void> markArrived(String bookingId, {String? driverId}) async {
    await _updateBookingStatus(bookingId, 'ARRIVED', driverId: driverId);
  }

  /// Start the trip (In Transit / In Progress)
  Future<void> startRide(String bookingId, {String? driverId}) async {
    await _updateBookingStatus(bookingId, 'IN_TRANSIT', driverId: driverId);
  }

  /// End / Complete the trip
  Future<Map<String, dynamic>> endRide(String bookingId, {String? driverId}) async {
    return await _updateBookingStatus(bookingId, 'COMPLETED', driverId: driverId);
  }

  /// Cancel trip
  Future<void> cancelRide(String bookingId, {required String reason, String? driverId}) async {
    await _updateBookingStatus(bookingId, 'CANCELLED', driverId: driverId, reason: reason);
  }

  /// Submit Passenger Feedback / Rating
  Future<void> submitFeedback(String bookingId, {required int rating, String? comments}) async {
    try {
      await _dio.post(
        '/bookings/$bookingId/feedback',
        data: {
          'rating': rating,
          'comments': comments ?? '',
        },
      );
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e, "Failed to submit feedback"));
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

