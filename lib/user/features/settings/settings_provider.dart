import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cab_booking/user/features/notifications/services/firebase_messaging_service.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart';

class SettingsState {
  final bool notificationsEnabled;
  final String language;
  final String bookingMode; // 'city' or 'courier'

  const SettingsState({
    this.notificationsEnabled = true,
    this.language = "English",
    this.bookingMode = "city",
  });

  SettingsState copyWith({
    bool? notificationsEnabled,
    String? language,
    String? bookingMode,
  }) {
    return SettingsState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
      bookingMode: bookingMode ?? this.bookingMode,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  static const _notificationsKey = 'settings_notifications_enabled';
  static const _languageKey = 'settings_language';
  static const _bookingModeKey = 'settings_booking_mode';

  @override
  SettingsState build() {
    _restore();
    return const SettingsState();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notifications = prefs.getBool(_notificationsKey) ?? true;
      final language = prefs.getString(_languageKey) ?? "English";
      final bookingMode = prefs.getString(_bookingModeKey) ?? "city";

      state = state.copyWith(
        notificationsEnabled: notifications,
        language: language,
        bookingMode: bookingMode,
      );
    } catch (e) {
      debugPrint("❌ Error restoring settings: $e");
    }
  }

  Future<void> setNotificationsEnabled(bool value) async {
    state = state.copyWith(notificationsEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, value);

    try {
      final fcmService = ref.read(firebaseMessagingServiceProvider);
      final token = ref.read(authProvider).token;

      if (value) {
        if (token != null && token.isNotEmpty) {
          await fcmService.setupInteractions(token);
        }
      } else {
        await fcmService.unregisterToken();
      }
    } catch (e) {
      debugPrint("⚠️ Failed to update FCM token registration on backend: $e");
    }
  }

  Future<void> setLanguage(String language) async {
    state = state.copyWith(language: language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);
  }

  Future<void> setBookingMode(String bookingMode) async {
    state = state.copyWith(bookingMode: bookingMode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bookingModeKey, bookingMode);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
