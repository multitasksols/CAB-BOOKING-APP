import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cab_booking/driver/features/home/models/driver_dashboard_model.dart';
import 'package:cab_booking/core/api/dio_client.dart';

final driverHomeServiceProvider = Provider<DriverHomeService>((ref) {
  final dio = ref.read(dioProvider); // Use your shared Dio provider
  return DriverHomeService(dio);
});

class DriverHomeService {
  final Dio _dio;

  DriverHomeService(this._dio);

  /// Dashboard
  Future<DriverDashboardModel> getDashboard() async {
    await Future.delayed(const Duration(milliseconds: 500));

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

  /// Online / Offline
  Future<void> updateDriverStatus(bool isOnline) async {
    try {
      await _dio.post(
        "/driver/status",
        data: {"status": isOnline ? "online" : "offline"},
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data["message"] ?? "Unable to update status");
    }
  }

  /// Current Ride
  Future<Map<String, dynamic>?> getCurrentRide() async {
    try {
      final response = await _dio.get("/driver/current-ride");

      return response.data["data"];
    } on DioException {
      return null;
    }
  }

  /// Driver Profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get("/driver/profile");

      return response.data["data"];
    } on DioException catch (e) {
      throw Exception(e.response?.data["message"] ?? "Unable to load profile");
    }
  }

  /// Today's Earnings
  Future<double> getTodayEarnings() async {
    try {
      final response = await _dio.get("/driver/today-earnings");

      return double.parse(response.data["data"]["earnings"].toString());
    } on DioException catch (e) {
      throw Exception(e.response?.data["message"] ?? "Unable to load earnings");
    }
  }

  /// Today's Trips
  Future<int> getTodayTrips() async {
    try {
      final response = await _dio.get("/driver/today-trips");

      return response.data["data"]["trips"] ?? 0;
    } on DioException catch (e) {
      throw Exception(e.response?.data["message"] ?? "Unable to load trips");
    }
  }
}
