import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/core/constants/dio_client.dart';
import '../models/driver_wallet_model.dart';

final driverWalletServiceProvider = Provider<DriverWalletService>((ref) {
  final dio = ref.read(dioProvider);
  return DriverWalletService(dio);
});

class DriverWalletService {
  final Dio _dio;

  DriverWalletService(this._dio);

  /// Fetch wallet balance and transactions
  Future<DriverWalletModel> getWalletDetails() async {
    try {
      final response = await _dio.get('/driver/wallet');
      if (response.data["data"] != null) {
        return DriverWalletModel.fromJson(response.data["data"]);
      }
      throw Exception("Invalid server response format");
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e, "Failed to load wallet details"));
    }
  }

  /// Submit withdrawal request
  Future<void> withdrawFunds(double amount, {String? notes}) async {
    try {
      await _dio.post(
        '/driver/wallet/withdraw',
        data: {
          'amount': amount,
          'notes': notes ?? 'Driver withdrawal',
        },
      );
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e, "Withdrawal request failed"));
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
