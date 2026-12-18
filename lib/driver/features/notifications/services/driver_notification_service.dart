import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/driver_notification_model.dart';

class DriverNotificationService {
  final Dio _dio;

  DriverNotificationService(this._dio);

  /// Fetch driver notifications from API (with fallback mock notifications)
  Future<List<DriverNotificationModel>> getNotifications() async {
    try {
      final response = await _dio.get('/drivers/me/notifications');
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> list = response.data['data'] ?? (response.data is List ? response.data : []);
        if (list.isNotEmpty) {
          return list.map((json) => DriverNotificationModel.fromJson(json)).toList();
        }
      }
    } on DioException catch (e) {
      debugPrint('⚠️ Driver notifications endpoint offline or unpopulated: ${e.message}');
    } catch (e) {
      debugPrint('⚠️ Error fetching driver notifications: $e');
    }

    // Default mock notification history tailored for Drivers
    return [
      DriverNotificationModel(
        id: '1',
        title: 'Ride Request Assigned',
        message: 'New ride assigned! Pickup at 123 Main St, Sydney.',
        type: DriverNotificationType.rideRequest,
        date: '10 mins ago',
        isRead: false,
        bookingId: 'booking-101',
        data: {'booking_id': 'booking-101'},
      ),
      DriverNotificationModel(
        id: '2',
        title: 'Weekly Earnings Payout',
        message: '\$450.00 has been transferred to your wallet balance.',
        type: DriverNotificationType.earnings,
        date: '2 hours ago',
        isRead: false,
        data: {},
      ),
      DriverNotificationModel(
        id: '3',
        title: '5 Star Passenger Rating',
        message: 'Jane Smith rated your service 5 stars: "Smooth & safe drive!"',
        type: DriverNotificationType.rating,
        date: 'Yesterday',
        isRead: true,
        data: {},
      ),
      DriverNotificationModel(
        id: '4',
        title: 'System Announcement',
        message: 'Driver peak hour incentive bonuses are active from 5 PM to 9 PM.',
        type: DriverNotificationType.system,
        date: 'Yesterday',
        isRead: true,
        data: {},
      ),
    ];
  }

  /// Mark notification as read
  Future<bool> markAsRead(String id) async {
    try {
      final response = await _dio.put('/drivers/me/notifications/$id/read');
      return response.statusCode == 200;
    } catch (_) {
      return true;
    }
  }

  /// Mark all notifications as read
  Future<bool> markAllAsRead() async {
    try {
      final response = await _dio.put('/drivers/me/notifications/read-all');
      return response.statusCode == 200;
    } catch (_) {
      return true;
    }
  }
}
