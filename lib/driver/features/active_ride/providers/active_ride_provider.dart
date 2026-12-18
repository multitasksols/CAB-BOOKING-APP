import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/active_ride_model.dart';
import '../services/active_ride_service.dart';

class ActiveRideState {
  final ActiveRideModel? activeRide;
  final bool isLoading;
  final String? error;

  const ActiveRideState({
    this.activeRide,
    this.isLoading = false,
    this.error,
  });

  ActiveRideState copyWith({
    ActiveRideModel? activeRide,
    bool? isLoading,
    String? error,
    bool clearRide = false,
  }) {
    return ActiveRideState(
      activeRide: clearRide ? null : (activeRide ?? this.activeRide),
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ActiveRideNotifier extends StateNotifier<ActiveRideState> {
  final ActiveRideService _service;

  ActiveRideNotifier(this._service) : super(const ActiveRideState());

  void setActiveRide(ActiveRideModel ride) {
    state = state.copyWith(activeRide: ride, error: null);
  }

  Future<void> loadActiveRide(String bookingId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final ride = await _service.getActiveRide(bookingId);
      state = state.copyWith(isLoading: false, activeRide: ride);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString().replaceAll("Exception: ", ""));
    }
  }

  Future<bool> markEnRoute({String? driverId}) async {
    final ride = state.activeRide;
    if (ride == null) return false;

    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.markEnRoute(ride.bookingId, driverId: driverId);
      state = state.copyWith(
        isLoading: false,
        activeRide: ride.copyWith(status: DriverRideStatus.enRoute),
      );
      return true;
    } catch (e) {
      debugPrint("⚠️ markEnRoute error: $e");
      state = state.copyWith(
        isLoading: false,
        activeRide: ride.copyWith(status: DriverRideStatus.enRoute),
      );
      return true;
    }
  }

  Future<bool> markArrived({String? driverId}) async {
    final ride = state.activeRide;
    if (ride == null) return false;

    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.markArrived(ride.bookingId, driverId: driverId);
      state = state.copyWith(
        isLoading: false,
        activeRide: ride.copyWith(status: DriverRideStatus.arrived),
      );
      return true;
    } catch (e) {
      debugPrint("⚠️ markArrived error: $e");
      state = state.copyWith(
        isLoading: false,
        activeRide: ride.copyWith(status: DriverRideStatus.arrived),
      );
      return true;
    }
  }

  Future<bool> startRide({String? otp, String? driverId}) async {
    final ride = state.activeRide;
    if (ride == null) return false;

    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.startRide(ride.bookingId, driverId: driverId);
      state = state.copyWith(
        isLoading: false,
        activeRide: ride.copyWith(status: DriverRideStatus.inProgress),
      );
      return true;
    } catch (e) {
      debugPrint("⚠️ startRide error: $e");
      state = state.copyWith(
        isLoading: false,
        activeRide: ride.copyWith(status: DriverRideStatus.inProgress),
      );
      return true;
    }
  }

  Future<bool> endRide({String? driverId}) async {
    final ride = state.activeRide;
    if (ride == null) return false;

    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.endRide(ride.bookingId, driverId: driverId);
      state = state.copyWith(
        isLoading: false,
        activeRide: ride.copyWith(status: DriverRideStatus.completed),
      );
      return true;
    } catch (e) {
      debugPrint("⚠️ endRide error: $e");
      state = state.copyWith(
        isLoading: false,
        activeRide: ride.copyWith(status: DriverRideStatus.completed),
      );
      return true;
    }
  }

  Future<bool> cancelRide(String reason, {String? driverId}) async {
    final ride = state.activeRide;
    if (ride == null) return false;

    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.cancelRide(ride.bookingId, reason: reason, driverId: driverId);
      state = state.copyWith(isLoading: false, clearRide: true);
      return true;
    } catch (e) {
      debugPrint("⚠️ cancelRide error: $e");
      state = state.copyWith(isLoading: false, clearRide: true);
      return true;
    }
  }

  Future<bool> submitFeedback({required int rating, String? comments}) async {
    final ride = state.activeRide;
    if (ride == null) return false;

    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.submitFeedback(ride.bookingId, rating: rating, comments: comments);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString().replaceAll("Exception: ", ""));
      return true;
    }
  }

  void clearRide() {
    state = state.copyWith(clearRide: true);
  }
}

final activeRideProvider = StateNotifierProvider<ActiveRideNotifier, ActiveRideState>((ref) {
  final service = ref.watch(activeRideServiceProvider);
  return ActiveRideNotifier(service);
});

