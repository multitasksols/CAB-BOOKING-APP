import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ride_request_model.dart';
import '../services/ride_request_service.dart';

class RideRequestState {
  final RideRequestModel? currentRequest;
  final bool isLoading;
  final String? error;

  const RideRequestState({
    this.currentRequest,
    this.isLoading = false,
    this.error,
  });

  RideRequestState copyWith({
    RideRequestModel? currentRequest,
    bool? isLoading,
    String? error,
    bool clearRequest = false,
  }) {
    return RideRequestState(
      currentRequest: clearRequest ? null : (currentRequest ?? this.currentRequest),
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class RideRequestNotifier extends StateNotifier<RideRequestState> {
  final RideRequestService _service;

  RideRequestNotifier(this._service) : super(const RideRequestState());

  void setIncomingRequest(RideRequestModel request) {
    state = state.copyWith(currentRequest: request, error: null);
  }

  Future<bool> acceptRide(String bookingId, {String? driverId}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.acceptRideRequest(bookingId, driverId: driverId);
      state = state.copyWith(isLoading: false, clearRequest: true);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString().replaceAll("Exception: ", ""));
      return false;
    }
  }

  Future<void> declineRide(String bookingId, {String? reason}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.declineRideRequest(bookingId, reason: reason);
    } catch (e) {
      // Ignore error on decline or log it
    } finally {
      state = state.copyWith(isLoading: false, clearRequest: true);
    }
  }

  void clearRequest() {
    state = state.copyWith(clearRequest: true);
  }
}

final rideRequestProvider = StateNotifierProvider<RideRequestNotifier, RideRequestState>((ref) {
  final service = ref.watch(rideRequestServiceProvider);
  return RideRequestNotifier(service);
});
