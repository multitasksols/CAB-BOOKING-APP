import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/core/constants/dio_client.dart';
import '../models/trip_history_model.dart';

final tripHistoryServiceProvider = Provider<TripHistoryService>((ref) {
  final dio = ref.read(dioProvider);
  return TripHistoryService(dio);
});

class TripHistoryService {
  final Dio _dio;

  TripHistoryService(this._dio);

  /// Fetch Driver Trips & History
  /// Endpoint: GET /bookings/all?page=1&limit=20
  Future<List<TripHistoryModel>> getTripHistory({int page = 1, int limit = 20}) async {
    try {
      final response = await _dio.get('/bookings/all', queryParameters: {
        'page': page,
        'limit': limit,
      });

      if (response.statusCode == 200 && response.data != null) {
        final dynamic rawData = response.data is Map ? response.data['data'] : response.data;
        final List<dynamic> data = rawData is List ? rawData : [];
        return data.map((json) => TripHistoryModel.fromJson(json as Map<String, dynamic>)).toList();
      }
      return [];
    } on DioException catch (e) {
      debugPrint('❌ [TripHistoryService] Error: ${e.message}');
      throw Exception(e.response?.data?['message'] ?? e.message ?? "Failed to load trips");
    } catch (e) {
      debugPrint('❌ [TripHistoryService] Unexpected error: $e');
      throw Exception(e.toString());
    }
  }
}
