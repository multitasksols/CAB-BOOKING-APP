import 'package:flutter/material.dart';

/// Global navigator key so the [FirebaseMessagingService] (which has no
/// BuildContext) can push the [NotificationScreen] when a push notification
/// is tapped — whether the app was in the background or launched from a
/// killed state.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
