import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/ride_model.dart';

class HistoryService {
  final Dio dio;

  HistoryService(this.dio);

  Future<List<RideModel>> getRideHistory() async {
    try {
      debugPrint('📤 [history] GET /bookings/my');

      final response = await dio.get("/bookings/my");

      debugPrint(
        '📥 [history] status=${response.statusCode} body=${response.data}',
      );

      if (response.statusCode == 200) {
        final List data = response.data is List
            ? response.data
            : (response.data is Map
                ? (response.data['data'] ?? response.data['bookings'] ?? [])
                : []);

        final rides = <RideModel>[];
        for (final ride in data) {
          try {
            rides.add(RideModel.fromJson(ride));
          } catch (e) {
            debugPrint('⚠️ [history] skipped bad record: $e');
          }
        }

        // Show most recent rides first. Fall back to id when the backend
        // didn't return a parseable timestamp.
        rides.sort((a, b) {
          final aTime = a.createdAt;
          final bTime = b.createdAt;

          if (aTime != null && bTime != null) {
            return bTime.compareTo(aTime);
          }

          if (aTime != null) return -1;
          if (bTime != null) return 1;

          return b.id.compareTo(a.id);
        });

        return rides;
      } else {
        throw Exception("Failed to load history");
      }
    } on DioException catch (e) {
      debugPrint('❌ [history] DioException: ${e.message}');
      debugPrint('❌ [history] response: ${e.response?.data}');
      throw Exception(e.response?.data?.toString() ?? e.message ?? e.toString());
    } catch (e) {
      debugPrint('❌ [history] error: $e');
      throw Exception(e.toString());
    }
  }
}
