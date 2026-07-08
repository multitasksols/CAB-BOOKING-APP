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

  Future<void> toggleStatus() async {
    final newStatus = !state;

    state = newStatus;

    try {
      await ref.read(driverHomeServiceProvider).updateDriverStatus(newStatus);
    } catch (e) {
      // Rollback if API fails
      state = !newStatus;
      rethrow;
    }
  }

  Future<void> setStatus(bool value) async {
    state = value;

    try {
      await ref.read(driverHomeServiceProvider).updateDriverStatus(value);
    } catch (e) {
      state = !value;
      rethrow;
    }
  }
}

/// Refresh Dashboard
final refreshDashboardProvider = Provider((ref) {
  return () {
    ref.invalidate(driverDashboardProvider);
  };
});
