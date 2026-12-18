import 'package:firebase_messaging/firebase_messaging.dart';

enum DriverNotificationType {
  rideRequest,
  tripUpdate,
  earnings,
  rating,
  system,
}

extension DriverNotificationTypeExtension on DriverNotificationType {
  static DriverNotificationType fromString(String? type) {
    switch (type?.toLowerCase()) {
      case 'new_ride_request':
      case 'ride_request':
      case 'booking_request':
        return DriverNotificationType.rideRequest;
      case 'trip_update':
      case 'ride_update':
      case 'assigned':
      case 'en_route':
      case 'in_transit':
      case 'completed':
        return DriverNotificationType.tripUpdate;
      case 'earnings':
      case 'payout':
      case 'wallet':
        return DriverNotificationType.earnings;
      case 'rating':
      case 'feedback':
        return DriverNotificationType.rating;
      case 'system':
      default:
        return DriverNotificationType.system;
    }
  }
}

class DriverNotificationModel {
  final String id;
  final String title;
  final String message;
  final DriverNotificationType type;
  final String date;
  final bool isRead;
  final String? bookingId;
  final Map<String, dynamic> data;

  const DriverNotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.date,
    required this.isRead,
    this.bookingId,
    required this.data,
  });

  DriverNotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    DriverNotificationType? type,
    String? date,
    bool? isRead,
    String? bookingId,
    Map<String, dynamic>? data,
  }) {
    return DriverNotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      date: date ?? this.date,
      isRead: isRead ?? this.isRead,
      bookingId: bookingId ?? this.bookingId,
      data: data ?? this.data,
    );
  }

  factory DriverNotificationModel.fromRemoteMessage(RemoteMessage message) {
    final rawType = message.data['type'] ?? message.data['notification_type'];
    return DriverNotificationModel(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: message.notification?.title ?? 'Driver Alert',
      message: message.notification?.body ?? '',
      type: DriverNotificationTypeExtension.fromString(rawType?.toString()),
      date: 'Just now',
      isRead: false,
      bookingId: message.data['booking_id']?.toString() ?? message.data['id']?.toString(),
      data: message.data,
    );
  }

  factory DriverNotificationModel.fromJson(Map<String, dynamic> json) {
    final rawIsRead = json['is_read'] ?? json['read'] ?? false;
    bool parsedIsRead = false;
    if (rawIsRead is bool) {
      parsedIsRead = rawIsRead;
    } else if (rawIsRead is int) {
      parsedIsRead = rawIsRead == 1;
    }

    return DriverNotificationModel(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: (json['title'] ?? json['subject'] ?? 'Driver Notification').toString(),
      message: (json['message'] ?? json['body'] ?? '').toString(),
      type: DriverNotificationTypeExtension.fromString(json['type']?.toString()),
      date: json['created_at'] ?? json['date'] ?? 'Today',
      isRead: parsedIsRead,
      bookingId: json['booking_id']?.toString(),
      data: json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : <String, dynamic>{},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type.name,
      'date': date,
      'is_read': isRead,
      'booking_id': bookingId,
      'data': data,
    };
  }
}
