import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/driver_profile_model.dart';
import '../services/driver_profile_service.dart';

final driverProfileProvider =
    StateNotifierProvider<DriverProfileNotifier, DriverProfileState>((ref) {
  final service = ref.watch(driverProfileServiceProvider);
  return DriverProfileNotifier(service);
});

class DriverProfileState {
  final bool isLoading;
  final String? error;
  final DriverProfileModel profile;

  /// Edit States
  final bool isPersonalEditing;
  final bool isVehicleEditing;

  const DriverProfileState({
    this.isLoading = false,
    this.error,
    this.profile = const DriverProfileModel(),
    this.isPersonalEditing = false,
    this.isVehicleEditing = false,
  });

  DriverProfileState copyWith({
    bool? isLoading,
    String? error,
    DriverProfileModel? profile,
    bool? isPersonalEditing,
    bool? isVehicleEditing,
  }) {
    return DriverProfileState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      profile: profile ?? this.profile,
      isPersonalEditing: isPersonalEditing ?? this.isPersonalEditing,
      isVehicleEditing: isVehicleEditing ?? this.isVehicleEditing,
    );
  }
}

class DriverProfileNotifier extends StateNotifier<DriverProfileState> {
  final DriverProfileService _service;

  DriverProfileNotifier(this._service) : super(const DriverProfileState());

  Future<void> loadProfile() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final profile = await _service.getProfile();

      state = state.copyWith(isLoading: false, profile: profile);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() async {
    await loadProfile();
  }

  /// -----------------------------
  /// Personal Information
  /// -----------------------------

  void startPersonalEditing() {
    state = state.copyWith(isPersonalEditing: true);
  }

  Future<void> savePersonal() async {
    state = state.copyWith(isLoading: true);

    // TODO:
    // await _service.updatePersonal(...);

    await Future.delayed(const Duration(milliseconds: 600));

    state = state.copyWith(isLoading: false, isPersonalEditing: false);
  }

  void cancelPersonalEditing() {
    state = state.copyWith(isPersonalEditing: false);
  }

  /// -----------------------------
  /// Vehicle Information
  /// -----------------------------

  void startVehicleEditing() {
    state = state.copyWith(isVehicleEditing: true);
  }

  Future<void> saveVehicle() async {
    state = state.copyWith(isLoading: true);

    // TODO:
    // await _service.updateVehicle(...);

    await Future.delayed(const Duration(milliseconds: 600));

    state = state.copyWith(isLoading: false, isVehicleEditing: false);
  }

  void cancelVehicleEditing() {
    state = state.copyWith(isVehicleEditing: false);
  }

  /// -----------------------------
  /// Update Personal Data
  /// -----------------------------

  void updatePersonalInfo({
    String? fullName,
    String? phone,
    String? email,
    String? address,
    String? city,
  }) {
    state = state.copyWith(
      profile: state.profile.copyWith(
        fullName: fullName,
        phone: phone,
        email: email,
        address: address,
        city: city,
      ),
    );
  }

  /// -----------------------------
  /// Update Vehicle Data
  /// -----------------------------

  void updateVehicleInfo({
    String? vehicleType,
    String? vehicleBrand,
    String? vehicleModel,
    String? vehicleYear,
    String? vehicleColor,
    String? vehicleNumber,
  }) {
    state = state.copyWith(
      profile: state.profile.copyWith(
        vehicleType: vehicleType,
        vehicleBrand: vehicleBrand,
        vehicleModel: vehicleModel,
        vehicleYear: vehicleYear,
        vehicleColor: vehicleColor,
        vehicleNumber: vehicleNumber,
      ),
    );
  }

  /// -----------------------------
  /// Profile Image
  /// -----------------------------

  void updateProfileImage(String imageUrl) {
    state = state.copyWith(
      profile: state.profile.copyWith(profileImage: imageUrl),
    );
  }

  void updateProfile(DriverProfileModel profile) {
    state = state.copyWith(profile: profile);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}
