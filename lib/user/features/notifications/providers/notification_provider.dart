import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref.read(apiClientProvider).dio);
});

class NotificationListNotifier extends AsyncNotifier<List<NotificationModel>> {
  @override
  Future<List<NotificationModel>> build() async {
    return ref.watch(notificationServiceProvider).getNotifications();
  }

  void addLocalNotification(NotificationModel notification) {
    if (state.valueOrNull != null) {
      state = AsyncData([notification, ...state.valueOrNull!]);
    } else {
      state = AsyncData([notification]);
    }
  }

  void markAllAsRead() {
    if (state.valueOrNull != null) {
      final updatedList = state.valueOrNull!.map((n) {
        return n.copyWith(isRead: true);
      }).toList();
      state = AsyncData(updatedList);
    }
  }
}

final notificationProvider = AsyncNotifierProvider<NotificationListNotifier, List<NotificationModel>>(() {
  return NotificationListNotifier();
});

/// Exposes count of unread notifications for badge icons
final unreadNotificationCountProvider = Provider<int>((ref) {
  final notificationsAsync = ref.watch(notificationProvider);
  final apiList = notificationsAsync.valueOrNull ?? [];
  return apiList.where((n) => !n.isRead).length;
});

/// Exposes the API base URL so the service can build absolute paths if needed.
final notificationBaseUrlProvider = Provider<String>(
  (ref) => ApiConstants.baseUrl,
);
