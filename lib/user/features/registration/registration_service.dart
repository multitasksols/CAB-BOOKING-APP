import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cab_booking/core/constants/dio_client.dart';

/// Submits a specialized service registration (e.g. School Transport
/// enrollment or NDIS participant onboarding) to the Admin dashboard.
///
/// These forms do NOT create an immediate ride booking — they submit a
/// registration record for approval and billing setup.
class RegistrationService {
  RegistrationService(this._dio);

  final Dio _dio;

  /// Universal registration endpoint. The [details] map is stored as
  /// dynamic JSON on the backend, so any key-value pairs expected by the
  /// Admin Dashboard can be passed through.
  Future<Map<String, dynamic>> submitRegistration({
    required String type,
    required String passengerName,
    required String phone,
    required String email,
    required Map<String, dynamic> details,
  }) async {
    final payload = {
      'type': type,
      'passenger_name': passengerName,
      'phone': phone,
      'email': email,
      'details': details,
    };

    debugPrint('📤 [registration] POST /registrations payload: $payload');

    final response = await _dio.post(
      '/registrations',
      data: payload,
    );

    debugPrint(
      '📥 [registration] status=${response.statusCode} body=${response.data}',
    );

    final data = response.data;
    // Some backends return 200/201 but embed an error in the body.
    if (data is Map) {
      final error = data['error'] ?? data['message'];
      if (error != null && error.toString().toLowerCase().contains('error')) {
        debugPrint('⚠️ [registration] backend returned an error in body: $error');
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: error.toString(),
        );
      }
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return data as Map<String, dynamic>;
    }

    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      message: 'Registration failed with status ${response.statusCode}',
    );
  }
}

final registrationServiceProvider = Provider<RegistrationService>((ref) {
  return RegistrationService(ref.read(dioProvider));
});
