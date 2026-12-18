import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/dio_client.dart';
import '../models/driver_notification_model.dart';
import '../services/driver_notification_service.dart';

final driverNotificationServiceProvider = Provider<DriverNotificationService>((ref) {
  final dio = ref.read(dioProvider);
  return DriverNotificationService(dio);
});

final driverNotificationProvider = FutureProvider<List<DriverNotificationModel>>((ref) async {
  return ref.watch(driverNotificationServiceProvider).getNotifications();
});

/// Exposes the unread count for driver notifications
final driverUnreadNotificationCountProvider = Provider<int>((ref) {
  final notificationsAsync = ref.watch(driverNotificationProvider);
  return notificationsAsync.maybeWhen(
    data: (list) => list.where((n) => !n.isRead).length,
    orElse: () => 0,
  );
});
