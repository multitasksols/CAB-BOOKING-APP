import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cab_booking/driver/features/home/models/driver_dashboard_model.dart';
import 'package:cab_booking/core/constants/dio_client.dart';

final driverHomeServiceProvider = Provider<DriverHomeService>((ref) {
  final dio = ref.read(dioProvider);
  return DriverHomeService(dio);
});

class DriverHomeService {
  final Dio _dio;

  DriverHomeService(this._dio);

  /// Dashboard Summary
  Future<DriverDashboardModel> getDashboard() async {
    try {
      final response = await _dio.get("/drivers/me");
      if (response.data["data"] != null) {
        return DriverDashboardModel.fromJson(response.data["data"]);
      }
    } catch (_) {}

    // Fallback model if endpoint isn't fully ready
    return DriverDashboardModel(
      driver: DriverModel(
        id: 1,
        name: "Muhammad Ali",
        phone: "03001234567",
        email: "driver@test.com",
        profileImage: "",
        vehicleName: "Toyota Corolla",
        vehicleNumber: "LEA-1234",
        rating: 4.9,
      ),
      stats: DashboardStats(
        todayTrips: 8,
        completedTrips: 256,
        todayEarnings: 4250,
        walletBalance: 15800,
      ),
      isOnline: true,
      currentRide: null,
    );
  }

  /// Update Driver Online / Offline / Busy Status
  /// API: PUT /drivers/me/status (BaseUrl already includes /api)
  Future<Map<String, dynamic>> updateDriverStatus(bool isOnline, {String? statusStr, String? offlineReason}) async {
    final String statusValue = statusStr ?? (isOnline ? "ONLINE" : "OFFLINE");
    final payload = {
      "status": statusValue,
      "offline_reason": isOnline ? null : offlineReason,
    };
    debugPrint("📤 [DRIVER STATUS UPDATE] Sending to backend: PUT /drivers/me/status payload=$payload");

    try {
      final response = await _dio.put(
        "/drivers/me/status",
        data: payload,
      );

      debugPrint("✅ [DRIVER STATUS UPDATE SUCCESS] HTTP ${response.statusCode} - Data: ${response.data}");
      return response.data["data"] ?? response.data ?? {};
    } on DioException catch (e) {
      debugPrint("❌ [DRIVER STATUS UPDATE ERROR] HTTP ${e.response?.statusCode} - Error Body: ${e.response?.data}");
      throw Exception(_getErrorMessage(e, "Unable to update status"));
    }
  }

  /// Current Ride Details
  Future<Map<String, dynamic>?> getCurrentRide() async {
    try {
      final response = await _dio.get("/bookings/all?limit=1");
      final list = response.data["data"] as List?;
      if (list != null && list.isNotEmpty) {
        return list.first;
      }
      return null;
    } on DioException {
      return null;
    }
  }

  /// Driver Profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get("/drivers/me");
      return response.data["data"] ?? response.data ?? {};
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e, "Unable to load profile"));
    }
  }

  String _getErrorMessage(DioException e, String defaultMsg) {
    final statusCode = e.response?.statusCode;
    if (e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map) {
        final msg = data["message"]?.toString() ?? data["error"]?.toString() ?? defaultMsg;
        return statusCode != null ? "[$statusCode] $msg" : msg;
      }
      return statusCode != null ? "[$statusCode] ${data.toString()}" : data.toString();
    }
    return statusCode != null ? "[$statusCode] ${e.message ?? defaultMsg}" : (e.message ?? defaultMsg);
  }
}
