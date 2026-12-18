import 'package:dio/dio.dart';
import '../models/notification_model.dart';

class NotificationService {
  final Dio dio;

  NotificationService(this.dio);

  Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await dio.get("/notifications");

      if (response.statusCode == 200) {
        final dynamic payload = response.data;
        final List data = payload is List
            ? payload
            : (payload is Map ? (payload['data'] ?? []) : <dynamic>[]);

        final list = data
            .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return list.where((n) {
          final title = n.title.toLowerCase();
          final body = n.message.toLowerCase();

          if (body.contains('you have been assigned') ||
              body.contains("you've been assigned") ||
              body.contains('assigned to a new ride') ||
              body.contains('new ride assigned') ||
              body.contains('you have a new ride') ||
              title.contains('new ride request') ||
              title.contains('new ride assigned') ||
              title.contains('ride request assigned')) {
            return false;
          }
          return true;
        }).toList();
      }

      throw Exception("Failed to load notifications");
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
