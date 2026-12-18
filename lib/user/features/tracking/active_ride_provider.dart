import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks the currently active (in-progress) booking ID so the user can
/// navigate back to the tracking screen from anywhere (e.g. the drawer)
/// even after leaving it. Persisted to disk so it survives app restarts
/// too — useful if the app is killed while a ride is still in progress.
class ActiveRideNotifier extends Notifier<String?> {
  static const String _prefsKey = 'active_booking_id';

  @override
  String? build() {
    _restoreFromDisk();
    return null;
  }

  Future<void> _restoreFromDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString(_prefsKey);
      if (savedId != null && savedId.isNotEmpty) {
        state = savedId;
      }
    } catch (e) {
      debugPrint('❌ Error restoring active ride id: $e');
    }
  }

  Future<void> setActiveRide(String bookingId) async {
    state = bookingId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, bookingId);
  }

  /// Call this once a ride is actually completed or cancelled — NOT when
  /// the user just taps "Done" to dismiss the tracking screen, since they
  /// should still be able to come back to it via the drawer.
  Future<void> clearActiveRide() async {
    state = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }
}

final activeRideProvider = NotifierProvider<ActiveRideNotifier, String?>(
  ActiveRideNotifier.new,
);
