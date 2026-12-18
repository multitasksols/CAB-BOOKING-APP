import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cab_booking/driver/features/home/models/driver_dashboard_model.dart';
import '../services/driver_home_service.dart';

/// Dashboard Provider
final driverDashboardProvider = FutureProvider<DriverDashboardModel>((
  ref,
) async {
  final service = ref.read(driverHomeServiceProvider);
  return service.getDashboard();
});

/// Online / Offline State
final driverOnlineProvider = StateNotifierProvider<DriverOnlineNotifier, bool>((
  ref,
) {
  return DriverOnlineNotifier(ref);
});

class DriverOnlineNotifier extends StateNotifier<bool> {
  DriverOnlineNotifier(this.ref) : super(false);

  final Ref ref;

  bool get isOnline => state;

  Future<String> toggleStatus() async {
    final newStatus = !state;
    state = newStatus;

    try {
      final res = await ref.read(driverHomeServiceProvider).updateDriverStatus(newStatus);
      final msg = res["message"]?.toString() ?? "Status updated to ${newStatus ? 'ONLINE' : 'OFFLINE'}";
      return "✅ $msg";
    } catch (e) {
      final errStr = e.toString().replaceAll("Exception: ", "");
      debugPrint("⚠️ Failed to update driver status on backend: $errStr");
      return "❌ Backend error: $errStr";
    }
  }

  Future<String> setStatus(bool value) async {
    state = value;

    try {
      final res = await ref.read(driverHomeServiceProvider).updateDriverStatus(value);
      final msg = res["message"]?.toString() ?? "Status updated to ${value ? 'ONLINE' : 'OFFLINE'}";
      return "✅ $msg";
    } catch (e) {
      final errStr = e.toString().replaceAll("Exception: ", "");
      debugPrint("⚠️ Failed to update driver status on backend: $errStr");
      return "❌ Backend error: $errStr";
    }
  }
}

/// Refresh Dashboard
final refreshDashboardProvider = Provider((ref) {
  return () {
    ref.invalidate(driverDashboardProvider);
  };
});
