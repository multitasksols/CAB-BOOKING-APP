import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/core/constants/dio_client.dart';
import 'package:cab_booking/driver/features/profile/services/driver_profile_service.dart';
import '../models/driver_register_model.dart';

final driverRegisterServiceProvider = Provider<DriverRegisterService>((ref) {
  final dio = ref.read(dioProvider);
  return DriverRegisterService(dio);
});

class DriverRegisterService {
  final Dio _dio;

  DriverRegisterService(this._dio);

  Future<bool> registerDriver({
    required DriverRegisterModel model,
    File? profileImage,
    File? licenseImage,
    File? cnicFront,
    File? cnicBack,
    File? vehicleRegistration,
  }) async {
    // TODO: TEMPORARY MOCK FOR UI TESTING (Uncomment when backend is ready)
    /*
    try {
      final Map<String, dynamic> data = model.toJson();

      if (profileImage != null) {
        data['profile_image'] = await MultipartFile.fromFile(
          profileImage.path,
          filename: profileImage.path.split('/').last,
        );
      }
      if (licenseImage != null) {
        data['license_image'] = await MultipartFile.fromFile(
          licenseImage.path,
          filename: licenseImage.path.split('/').last,
        );
      }
      if (cnicFront != null) {
        data['cnic_front'] = await MultipartFile.fromFile(
          cnicFront.path,
          filename: cnicFront.path.split('/').last,
        );
      }
      if (cnicBack != null) {
        data['cnic_back'] = await MultipartFile.fromFile(
          cnicBack.path,
          filename: cnicBack.path.split('/').last,
        );
      }
      if (vehicleRegistration != null) {
        data['vehicle_registration'] = await MultipartFile.fromFile(
          vehicleRegistration.path,
          filename: vehicleRegistration.path.split('/').last,
        );
      }

      final formData = FormData.fromMap(data);

      final response = await _dio.post('/driver/register', data: formData);

      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? e.message ?? 'Network error');
    }
    */

    // Simulate 1.2 second upload and database write delay
    await Future.delayed(const Duration(milliseconds: 1200));

    // Update local mocked status to true
    DriverProfileService.setMockRegistered(true);

    return true;
  }
}
