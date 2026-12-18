import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationModel {
  final String title;
  final String message;
  final String date;
  final bool isRead;
  final Map<String, dynamic> data;

  NotificationModel({
    required this.title,
    required this.message,
    required this.date,
    required this.isRead,
    required this.data,
  });

  NotificationModel copyWith({
    String? title,
    String? message,
    String? date,
    bool? isRead,
    Map<String, dynamic>? data,
  }) {
    return NotificationModel(
      title: title ?? this.title,
      message: message ?? this.message,
      date: date ?? this.date,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
    );
  }

  /// Factory to parse an incoming Firebase Push Notification
  factory NotificationModel.fromRemoteMessage(RemoteMessage message) {
    return NotificationModel(
      title: message.notification?.title ?? 'New Notification',
      message: message.notification?.body ?? '',
      date: DateTime.now().toLocal().toString().split(' ')[0],
      isRead: false,
      data: message.data,
    );
  }

  /// Factory to parse a database JSON payload from your REST API
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    // Dynamic type evaluation to protect against integer mappings (1/0) from APIs
    final rawIsRead = json['is_read'] ?? json['read'] ?? false;
    bool parsedIsRead = false;
    if (rawIsRead is bool) {
      parsedIsRead = rawIsRead;
    } else if (rawIsRead is int) {
      parsedIsRead = rawIsRead == 1;
    }

    return NotificationModel(
      title: (json['title'] ?? json['subject'] ?? 'Notification').toString(),
      message: (json['message'] ?? json['body'] ?? '').toString(),
      date: (json['created_at'] ?? json['date'] ?? '').toString(),
      isRead: parsedIsRead,
      data: json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : <String, dynamic>{},
    );
  }
}
