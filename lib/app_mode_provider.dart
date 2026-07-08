import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppMode { passenger, driver }

class AppModeNotifier extends StateNotifier<AppMode> {
  AppModeNotifier() : super(AppMode.passenger); // Default mode is Passenger

  void switchToPassenger() => state = AppMode.passenger;
  void switchToDriver() => state = AppMode.driver;
}

final appModeProvider = StateNotifierProvider<AppModeNotifier, AppMode>((ref) {
  return AppModeNotifier();
});
