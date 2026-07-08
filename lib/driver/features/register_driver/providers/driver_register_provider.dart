import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/driver_register_model.dart';

final driverRegisterProvider =
    StateNotifierProvider<DriverRegisterNotifier, DriverRegisterState>(
      (ref) => DriverRegisterNotifier(),
    );

class DriverRegisterState {
  final DriverRegisterModel model;

  final int currentStep;

  final bool isLoading;

  final File? profileImage;
  final File? licenseImage;
  final File? cnicFrontImage;
  final File? cnicBackImage;
  final File? vehicleRegistrationImage;

  const DriverRegisterState({
    this.model = const DriverRegisterModel(),
    this.currentStep = 0,
    this.isLoading = false,
    this.profileImage,
    this.licenseImage,
    this.cnicFrontImage,
    this.cnicBackImage,
    this.vehicleRegistrationImage,
  });

  DriverRegisterState copyWith({
    DriverRegisterModel? model,
    int? currentStep,
    bool? isLoading,
    File? profileImage,
    File? licenseImage,
    File? cnicFrontImage,
    File? cnicBackImage,
    File? vehicleRegistrationImage,
  }) {
    return DriverRegisterState(
      model: model ?? this.model,
      currentStep: currentStep ?? this.currentStep,
      isLoading: isLoading ?? this.isLoading,
      profileImage: profileImage ?? this.profileImage,
      licenseImage: licenseImage ?? this.licenseImage,
      cnicFrontImage: cnicFrontImage ?? this.cnicFrontImage,
      cnicBackImage: cnicBackImage ?? this.cnicBackImage,
      vehicleRegistrationImage:
          vehicleRegistrationImage ?? this.vehicleRegistrationImage,
    );
  }
}

class DriverRegisterNotifier extends StateNotifier<DriverRegisterState> {
  DriverRegisterNotifier() : super(const DriverRegisterState());

  //----------------------------
  // Navigation
  //----------------------------

  void nextStep() {
    if (state.currentStep < 3) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  //----------------------------
  // Personal
  //----------------------------

  void updateFullName(String value) {
    state = state.copyWith(model: state.model.copyWith(fullName: value));
  }

  void updateEmail(String value) {
    state = state.copyWith(model: state.model.copyWith(email: value));
  }

  void updatePhone(String value) {
    state = state.copyWith(model: state.model.copyWith(phone: value));
  }

  void updateCnic(String value) {
    state = state.copyWith(model: state.model.copyWith(cnic: value));
  }

  void updateDob(String value) {
    state = state.copyWith(model: state.model.copyWith(dateOfBirth: value));
  }

  void updateAddress(String value) {
    state = state.copyWith(model: state.model.copyWith(address: value));
  }

  void updateCity(String value) {
    state = state.copyWith(model: state.model.copyWith(city: value));
  }

  //----------------------------
  // Vehicle
  //----------------------------

  void updateVehicleType(String value) {
    state = state.copyWith(model: state.model.copyWith(vehicleType: value));
  }

  void updateVehicleBrand(String value) {
    state = state.copyWith(model: state.model.copyWith(vehicleBrand: value));
  }

  void updateVehicleModel(String value) {
    state = state.copyWith(model: state.model.copyWith(vehicleModel: value));
  }

  void updateVehicleYear(String value) {
    state = state.copyWith(model: state.model.copyWith(vehicleYear: value));
  }

  void updateVehicleColor(String value) {
    state = state.copyWith(model: state.model.copyWith(vehicleColor: value));
  }

  void updateVehicleNumber(String value) {
    state = state.copyWith(model: state.model.copyWith(vehicleNumber: value));
  }

  //----------------------------
  // Images
  //----------------------------

  void setProfileImage(File file) {
    state = state.copyWith(profileImage: file);
  }

  void setLicenseImage(File file) {
    state = state.copyWith(licenseImage: file);
  }

  void setCnicFront(File file) {
    state = state.copyWith(cnicFrontImage: file);
  }

  void setCnicBack(File file) {
    state = state.copyWith(cnicBackImage: file);
  }

  void setVehicleRegistration(File file) {
    state = state.copyWith(vehicleRegistrationImage: file);
  }

  //----------------------------
  // Loading
  //----------------------------

  void setLoading(bool value) {
    state = state.copyWith(isLoading: value);
  }

  //----------------------------
  // Reset
  //----------------------------

  void clear() {
    state = const DriverRegisterState();
  }
}
