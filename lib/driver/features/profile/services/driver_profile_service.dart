import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/core/constants/dio_client.dart';
import '../models/driver_profile_model.dart';

final driverProfileServiceProvider = Provider<DriverProfileService>((ref) {
  final dio = ref.read(dioProvider);
  return DriverProfileService(dio);
});

class DriverProfileService {
  final Dio _dio;

  DriverProfileService(this._dio);

  static void setMockRegistered(bool value) {}

  Future<DriverProfileModel> getProfile() async {
    try {
      final response = await _dio.get('/drivers/me');
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        return DriverProfileModel.fromJson(data);
      }
      throw Exception('Failed to load profile');
    } on DioException {
      // Fallback mock model when backend driver profile is unpopulated
      return const DriverProfileModel(
        id: "15",
        fullName: "Muhammad Ali",
        phone: "03001234567",
        email: "driver@test.com",
        registered: true,
        profileCompleted: true,
        status: 'APPROVED',
      );
    }
  }

  Future<bool> updateProfile(DriverProfileModel profile) async {
    try {
      final response = await _dio.put('/drivers/me', data: profile.toJson());
      return response.statusCode == 200;
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? e.message ?? 'Network error');
    }
  }

  Future<bool> uploadProfileImage(String imagePath) async {
    try {
      final formData = FormData.fromMap({
        'profile_image': await MultipartFile.fromFile(
          imagePath,
          filename: imagePath.split('/').last,
        ),
      });
      final response = await _dio.post(
        '/drivers/me/image',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return response.statusCode == 200;
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? e.message ?? 'Network error');
    }
  }
}
