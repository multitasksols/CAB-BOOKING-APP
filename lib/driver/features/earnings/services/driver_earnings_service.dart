import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/core/constants/dio_client.dart';
import '../models/driver_earnings_model.dart';

final driverEarningsServiceProvider = Provider<DriverEarningsService>((ref) {
  final dio = ref.read(dioProvider);
  return DriverEarningsService(dio);
});

class DriverEarningsService {
  final Dio _dio;

  DriverEarningsService(this._dio);

  /// Fetch earnings for specified period ('daily', 'weekly', 'monthly')
  Future<DriverEarningsModel> getEarnings(String period) async {
    try {
      final response = await _dio.get('/driver/earnings', queryParameters: {'period': period});
      if (response.data["data"] != null) {
        return DriverEarningsModel.fromJson(response.data["data"]);
      }
      throw Exception("Invalid server response format");
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e, "Failed to load $period earnings"));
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
