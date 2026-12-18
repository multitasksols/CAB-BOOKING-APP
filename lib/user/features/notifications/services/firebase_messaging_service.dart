import 'dart:async';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/network/api_client.dart';
import '../../settings/settings_provider.dart';
import '../models/notification_model.dart';
import '../providers/notification_provider.dart';
import '../notification_screen.dart';
import '../../../../driver/features/notifications/driver_notification_screen.dart';
import '../../../../core/navigation/navigator_key.dart';
import '../../../../app_mode_provider.dart';
import '../../auth/auth_provider.dart';

// Top-level reactive provider for the active in-app push banner
final latestPushProvider = StateProvider<NotificationModel?>((ref) => null);

// Riverpod Provider to manage the service lifetime and inject dependencies
final firebaseMessagingServiceProvider = Provider<FirebaseMessagingService>((
  ref,
) {
  final service = FirebaseMessagingService.instance;
  service.attachRef(ref);
  return service;
});

/// Android notification channel used to display foreground pushes in the
/// system tray (FCM does NOT show them automatically while the app is open).
const AndroidNotificationChannel _channel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  description: 'This channel is used for important cab booking notifications.',
  importance: Importance.high,
);

class FirebaseMessagingService {
  FirebaseMessagingService._privateConstructor();
  static final FirebaseMessagingService instance =
      FirebaseMessagingService._privateConstructor();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  Ref? _ref;
  String? _token;
  String? _lastAuthToken;
  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _foregroundMessageSubscription;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSubscription;

  void attachRef(Ref ref) {
    _ref = ref;
  }

  /// Filters out notifications that do not belong to the currently active user role / app mode.
  /// (e.g. Passenger notifications will not show up when logged in as Driver, and vice versa).
  bool _shouldProcessNotification(RemoteMessage message) {
    if (_ref == null) return true;

    final currentAppMode = _ref!.read(appModeProvider);
    final userRole = _ref!.read(authProvider).userRole?.toUpperCase();

    final targetRole = (message.data['role'] ?? message.data['target_role'] ?? message.data['recipient_role'])?.toString().toUpperCase();
    final type = (message.data['type'] ?? message.data['notification_type'])?.toString().toLowerCase();

    final title = (message.notification?.title ?? message.data['title'] ?? '').toString().toLowerCase();
    final body = (message.notification?.body ?? message.data['body'] ?? '').toString().toLowerCase();

    final isDriver = currentAppMode == AppMode.driver || userRole == 'DRIVER';

    if (isDriver) {
      // In Driver mode/role: Filter out passenger-only notifications
      if (targetRole == 'PASSENGER' || targetRole == 'USER' || targetRole == 'CUSTOMER') {
        debugPrint('🔕 Suppressed passenger notification while logged in as Driver. Target Role: $targetRole');
        return false;
      }
      if (type == 'driver_assigned' || type == 'driver_arrived' || type == 'passenger_promo') {
        debugPrint('🔕 Suppressed passenger-specific notification type ($type) in Driver mode.');
        return false;
      }
      // Passenger text detection: "your ride status is now", "your ride", "your booking", "driver assigned to your"
      if (body.contains('your ride status is now') ||
          body.contains('your ride has') ||
          body.contains('your booking') ||
          body.contains('driver assigned to your') ||
          title.contains('driver assigned')) {
        debugPrint('🔕 Suppressed passenger notification text ("$body") in Driver mode.');
        return false;
      }
    } else {
      // In Passenger mode/role: Filter out driver-only notifications
      if (targetRole == 'DRIVER' || targetRole == 'CAPTAIN') {
        debugPrint('🔕 Suppressed driver notification while in Passenger mode. Target Role: $targetRole');
        return false;
      }
      if (type == 'new_ride_request' ||
          type == 'driver_payout' ||
          type == 'driver_alert' ||
          type == 'new_ride_assigned' ||
          type == 'ride_assigned_driver') {
        debugPrint('🔕 Suppressed driver-specific notification type ($type) in Passenger mode.');
        return false;
      }
      // Driver text detection: "you have been assigned", "you've been assigned", "assigned to a new ride", "new ride assigned", "you have a new ride", "rid #", "ride #"
      if (body.contains('you have been assigned') ||
          body.contains("you've been assigned") ||
          body.contains('assigned to a new ride') ||
          body.contains('new ride assigned') ||
          body.contains('you have a new ride') ||
          body.contains('rid #') ||
          body.contains('ride #') ||
          title.contains('new ride request') ||
          title.contains('new ride assigned') ||
          title.contains('ride request assigned')) {
        debugPrint('🔕 Suppressed driver notification text ("$body") in Passenger mode.');
        return false;
      }
    }

    return true;
  }

  /// Entry point called after successful login or during app startup with valid JWT
  Future<void> setupInteractions(String userAuthToken) async {
    if (kIsWeb) {
      debugPrint('🌐 Web platform detected. Skipping push notification setup.');
      return;
    }
    _lastAuthToken = userAuthToken;

    // 1. Request OS level permissions (iOS and Android 13+)
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      debugPrint('🔔 Push Notifications: User granted permission.');

      // 2. Initialize local notifications + create the Android channel so
      //    foreground pushes actually appear in the system tray.
      await _initLocalNotifications();

      // 3. On iOS, allow FCM to show the notification while the app is in the
      //    foreground (otherwise it is delivered silently).
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // 4. Fetch current FCM token and send to backend
      await _retrieveAndRegisterToken();

      // 5. Keep token fresh in backend database if FCM rotates it
      _tokenRefreshSubscription?.cancel();
      _tokenRefreshSubscription = _messaging.onTokenRefresh.listen((newToken) {
        _token = newToken;
        _saveTokenToBackend(newToken);
      });
    } else {
      debugPrint('🔕 Push Notifications: User declined permissions.');
    }

    // 6. Handle incoming foreground messages reactively
    _foregroundMessageSubscription?.cancel();
    _foregroundMessageSubscription = FirebaseMessaging.onMessage.listen((
      RemoteMessage message,
    ) {
      debugPrint('✉️ ================= FOREGROUND PUSH RECEIVED =================');
      debugPrint('✉️ Title: ${message.notification?.title}');
      debugPrint('✉️ Body: ${message.notification?.body}');
      debugPrint('✉️ Data Payload: ${message.data}');
      debugPrint('✉️ Message ID: ${message.messageId}');
      debugPrint('✉️ =============================================================');

      if (!_shouldProcessNotification(message)) return;

      if (_ref != null) {
        final notificationsEnabled = _ref!.read(settingsProvider).notificationsEnabled;
        if (!notificationsEnabled) {
          debugPrint('🔕 Foreground push notification suppressed: User turned off notifications in settings.');
          return;
        }
      }

      final notification = NotificationModel.fromRemoteMessage(message);

      // Show a real system notification in the tray (works while app is open).
      _showLocalNotification(message);

      if (_ref != null) {
        // Check if this is a School Transport Registration Update
        if (message.data['status'] != null && message.data['registrationId'] != null) {
          final status = message.data['status'];
          debugPrint('🚌 Registration Status Update: $status');
          
          final context = navigatorKey.currentContext;
          if (context != null) {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Row(
                  children: [
                    Icon(
                      status.toString().toUpperCase() == 'ACCEPTED' 
                          ? Icons.check_circle 
                          : Icons.info,
                      color: status.toString().toUpperCase() == 'ACCEPTED' 
                          ? Colors.green 
                          : const Color(0xFFFD8A37),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        "Registration Update",
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
                content: Text(
                  message.notification?.body ?? 'Your school transport registration status is now: $status',
                  style: const TextStyle(fontSize: 15),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text("OK", style: TextStyle(color: Color(0xFFFD8A37), fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }
        }

        // Emit latest push to show an in-app banner alert
        _ref!.read(latestPushProvider.notifier).state = notification;

        // Push directly to the state list. This instantly updates the UI (badges and lists) 
        // without doing a full API refresh.
        _ref!.read(notificationProvider.notifier).addLocalNotification(notification);
      }
    });

    // 7. Handle taps on a notification that arrived while the app was in the
    //    BACKGROUND (but still alive).
    _onMessageOpenedAppSubscription?.cancel();
    _onMessageOpenedAppSubscription = FirebaseMessaging.onMessageOpenedApp
        .listen((RemoteMessage message) {
      debugPrint('📲 Notification tapped while app in background.');
      if (_shouldProcessNotification(message)) {
        
        if (message.data['status'] != null && message.data['registrationId'] != null) {
          final status = message.data['status'];
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final context = navigatorKey.currentContext;
            if (context != null) {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: Row(
                    children: [
                      Icon(
                        status.toString().toUpperCase() == 'ACCEPTED' ? Icons.check_circle : Icons.info,
                        color: status.toString().toUpperCase() == 'ACCEPTED' ? Colors.green : const Color(0xFFFD8A37),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          "Registration Update",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                  content: Text(
                    message.notification?.body ?? 'Your school transport registration status is now: $status',
                    style: const TextStyle(fontSize: 15),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("OK", style: TextStyle(color: Color(0xFFFD8A37), fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            }
          });
        }
        
        _openNotificationScreen();
      }
    });

    // 8. Handle a notification that launched the app from a KILLED state.
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null && _shouldProcessNotification(initialMessage)) {
      debugPrint('🚀 App launched from notification tap (killed state).');
      // Defer until the navigator is ready.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (initialMessage.data['status'] != null && initialMessage.data['registrationId'] != null) {
          final status = initialMessage.data['status'];
          final context = navigatorKey.currentContext;
          if (context != null) {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Row(
                  children: [
                    Icon(
                      status.toString().toUpperCase() == 'ACCEPTED' ? Icons.check_circle : Icons.info,
                      color: status.toString().toUpperCase() == 'ACCEPTED' ? Colors.green : const Color(0xFFFD8A37),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        "Registration Update",
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
                content: Text(
                  initialMessage.notification?.body ?? 'Your school transport registration status is now: $status',
                  style: const TextStyle(fontSize: 15),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text("OK", style: TextStyle(color: Color(0xFFFD8A37), fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }
        }
        _openNotificationScreen();
      });
    }
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_notification',
    );
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (_) {
        // Tapping the foreground local notification opens the list.
        _openNotificationScreen();
      },
    );

    // Register the channel on Android (required for importance to take effect).
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
  }

  void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// Pushes the appropriate NotificationScreen using the global navigator key so it works
  /// regardless of which widget currently holds the BuildContext.
  void _openNotificationScreen() {
    final context = navigatorKey.currentContext;
    if (context != null) {
      bool isDriver = false;
      if (_ref != null) {
        final currentAppMode = _ref!.read(appModeProvider);
        final userRole = _ref!.read(authProvider).userRole?.toUpperCase();
        isDriver = currentAppMode == AppMode.driver || userRole == 'DRIVER';
        
        // Mark all notifications as read locally
        _ref!.read(notificationProvider.notifier).markAllAsRead();
      }

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => isDriver
              ? const DriverNotificationScreen()
              : const NotificationScreen(),
        ),
      );
    }
  }

  Future<void> _retrieveAndRegisterToken() async {
    try {
      _token = await _messaging.getToken();
      if (_token != null) {
        debugPrint('🔑 Retrieved FCM Token: $_token');
        await _saveTokenToBackend(_token!);
      }
    } catch (e) {
      debugPrint('❌ Failed to fetch FCM Token: $e');
    }
  }

  /// Sends the token to the backend using the authenticated Dio client configuration
  Future<void> _saveTokenToBackend(String fcmToken) async {
    if (_lastAuthToken == null || _ref == null) {
      debugPrint(
        '⚠️ Token registration skipped: Missing active auth session (token: ${_lastAuthToken != null}) or Riverpod Ref (ref: ${_ref != null}).',
      );
      return;
    }

    try {
      final dio = _ref!.read(apiClientProvider).dio;
      debugPrint('📤 Registering FCM token to backend at: ${dio.options.baseUrl}/api/auth/fcm-token');

      final response = await dio.post(
        '/api/auth/fcm-token',
        data: {'fcm_token': fcmToken},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_lastAuthToken',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ FCM token registered successfully with backend. Data: ${response.data}');
      } else {
        debugPrint(
          '❌ Failed to register FCM token. Server responded with HTTP ${response.statusCode}. Body: ${response.data}',
        );
      }
    } on DioException catch (dioErr) {
      debugPrint('❌ DioException registering FCM token:');
      debugPrint('   - Endpoint: ${dioErr.requestOptions.path}');
      debugPrint('   - Status code: ${dioErr.response?.statusCode}');
      debugPrint('   - Response data: ${dioErr.response?.data}');
      debugPrint('   - Message: ${dioErr.message}');
    } catch (e) {
      debugPrint('❌ Unexpected error registering FCM token: $e');
    }
  }

  /// Deletes the FCM token from the backend database (sets to empty) to stop background pushes
  Future<void> unregisterToken() async {
    if (_lastAuthToken == null || _ref == null) return;

    try {
      final dio = _ref!.read(apiClientProvider).dio;
      debugPrint('📤 Unregistering FCM token from backend...');

      final response = await dio.post(
        '/api/auth/fcm-token',
        data: {'fcm_token': ''},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_lastAuthToken',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ FCM token unregistered successfully with backend.');
      } else {
        debugPrint('⚠️ FCM unregister endpoint returned HTTP ${response.statusCode}.');
      }
    } catch (e) {
      debugPrint('⚠️ Ignored FCM unregister error during logout: $e');
    }
  }

  /// Cancels active listeners to prevent resource leaks upon user log out
  void dispose() {
    _tokenRefreshSubscription?.cancel();
    _foregroundMessageSubscription?.cancel();
    _onMessageOpenedAppSubscription?.cancel();
    _lastAuthToken = null;
    _token = null;
  }
}
