import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../models/notification_model.dart';
import '../services/notification_service.dart';

final notificationDioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: "https://your-api.com/api",

      connectTimeout: const Duration(seconds: 20),

      receiveTimeout: const Duration(seconds: 20),
    ),
  );
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref.read(notificationDioProvider));
});

final notificationProvider = FutureProvider<List<NotificationModel>>((
  ref,
) async {
  return ref.read(notificationServiceProvider).getNotifications();
});
