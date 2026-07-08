import 'package:dio/dio.dart';

import '../models/notification_model.dart';

class NotificationService {
  final Dio dio;

  NotificationService(this.dio);

  Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await dio.get("/notifications");

      if (response.statusCode == 200) {
        final List data = response.data['data'] ?? [];

        return data.map((e) => NotificationModel.fromJson(e)).toList();
      }

      throw Exception("Failed to load notifications");
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
