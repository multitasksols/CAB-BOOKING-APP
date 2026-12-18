import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DriverSettingsState {
  // Ride Preferences
  final bool autoAcceptRides;
  final double maxSearchRadiusKm;
  final bool acceptCashPayments;
  final bool destinationFilterEnabled;
  final String preferredDestination;

  // Navigation & Voice
  final String navigationApp; // 'Google Maps', 'Waze', 'In-App Navigation'
  final bool voiceGuidanceEnabled;
  final String soundVolume; // 'High', 'Medium', 'Low'

  // Notifications & Sound
  final bool newRideSoundAlert;
  final String alertRingtone; // 'Chime', 'Horn', 'Bell'
  final bool earningsAlerts;

  // Safety & Display
  final bool speedWarningEnabled;
  final String emergencyContact;
  final String themeMode; // 'System', 'Dark', 'Light'

  const DriverSettingsState({
    this.autoAcceptRides = false,
    this.maxSearchRadiusKm = 15.0,
    this.acceptCashPayments = true,
    this.destinationFilterEnabled = false,
    this.preferredDestination = '',
    this.navigationApp = 'Google Maps',
    this.voiceGuidanceEnabled = true,
    this.soundVolume = 'High',
    this.newRideSoundAlert = true,
    this.alertRingtone = 'Chime',
    this.earningsAlerts = true,
    this.speedWarningEnabled = true,
    this.emergencyContact = '',
    this.themeMode = 'System',
  });

  DriverSettingsState copyWith({
    bool? autoAcceptRides,
    double? maxSearchRadiusKm,
    bool? acceptCashPayments,
    bool? destinationFilterEnabled,
    String? preferredDestination,
    String? navigationApp,
    bool? voiceGuidanceEnabled,
    String? soundVolume,
    bool? newRideSoundAlert,
    String? alertRingtone,
    bool? earningsAlerts,
    bool? speedWarningEnabled,
    String? emergencyContact,
    String? themeMode,
  }) {
    return DriverSettingsState(
      autoAcceptRides: autoAcceptRides ?? this.autoAcceptRides,
      maxSearchRadiusKm: maxSearchRadiusKm ?? this.maxSearchRadiusKm,
      acceptCashPayments: acceptCashPayments ?? this.acceptCashPayments,
      destinationFilterEnabled: destinationFilterEnabled ?? this.destinationFilterEnabled,
      preferredDestination: preferredDestination ?? this.preferredDestination,
      navigationApp: navigationApp ?? this.navigationApp,
      voiceGuidanceEnabled: voiceGuidanceEnabled ?? this.voiceGuidanceEnabled,
      soundVolume: soundVolume ?? this.soundVolume,
      newRideSoundAlert: newRideSoundAlert ?? this.newRideSoundAlert,
      alertRingtone: alertRingtone ?? this.alertRingtone,
      earningsAlerts: earningsAlerts ?? this.earningsAlerts,
      speedWarningEnabled: speedWarningEnabled ?? this.speedWarningEnabled,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class DriverSettingsNotifier extends StateNotifier<DriverSettingsState> {
  DriverSettingsNotifier() : super(const DriverSettingsState()) {
    _loadSettings();
  }

  static const _keyAutoAccept = 'driver_auto_accept';
  static const _keySearchRadius = 'driver_search_radius';
  static const _keyAcceptCash = 'driver_accept_cash';
  static const _keyNavApp = 'driver_nav_app';
  static const _keyVoiceGuidance = 'driver_voice_guidance';
  static const _keyEmergencyContact = 'driver_emergency_contact';

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      autoAcceptRides: prefs.getBool(_keyAutoAccept) ?? false,
      maxSearchRadiusKm: prefs.getDouble(_keySearchRadius) ?? 15.0,
      acceptCashPayments: prefs.getBool(_keyAcceptCash) ?? true,
      navigationApp: prefs.getString(_keyNavApp) ?? 'Google Maps',
      voiceGuidanceEnabled: prefs.getBool(_keyVoiceGuidance) ?? true,
      emergencyContact: prefs.getString(_keyEmergencyContact) ?? '',
    );
  }

  Future<void> toggleAutoAccept(bool value) async {
    state = state.copyWith(autoAcceptRides: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAutoAccept, value);
  }

  Future<void> setSearchRadius(double radius) async {
    state = state.copyWith(maxSearchRadiusKm: radius);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keySearchRadius, radius);
  }

  Future<void> toggleAcceptCash(bool value) async {
    state = state.copyWith(acceptCashPayments: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAcceptCash, value);
  }

  Future<void> setNavigationApp(String appName) async {
    state = state.copyWith(navigationApp: appName);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNavApp, appName);
  }

  Future<void> toggleVoiceGuidance(bool value) async {
    state = state.copyWith(voiceGuidanceEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyVoiceGuidance, value);
  }

  Future<void> toggleNewRideSoundAlert(bool value) async {
    state = state.copyWith(newRideSoundAlert: value);
  }

  Future<void> setAlertRingtone(String ringtone) async {
    state = state.copyWith(alertRingtone: ringtone);
  }

  Future<void> toggleSpeedWarning(bool value) async {
    state = state.copyWith(speedWarningEnabled: value);
  }

  Future<void> setEmergencyContact(String contact) async {
    state = state.copyWith(emergencyContact: contact);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyEmergencyContact, contact);
  }
}

final driverSettingsProvider =
    StateNotifierProvider<DriverSettingsNotifier, DriverSettingsState>((ref) {
  return DriverSettingsNotifier();
});
