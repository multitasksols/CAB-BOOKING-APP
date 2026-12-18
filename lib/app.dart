// lib/app.dart
import 'package:cab_booking/user/features/auth/login_screen.dart';
import 'package:cab_booking/driver/features/auth/driver_login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import your screens and gates
import 'package:cab_booking/user/features/home/home_screen.dart';
import 'package:cab_booking/driver/features/auth/driver_auth_gate.dart';

import 'package:cab_booking/user/features/auth/auth_provider.dart'; // 👈 Import authProvider

import 'package:cab_booking/app_mode_provider.dart';
import 'package:cab_booking/core/navigation/navigator_key.dart';
import 'package:cab_booking/splash_screen.dart';
import 'package:cab_booking/role_selection_screen.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Cab Booking',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFD8A37),
          primary: const Color(0xFFFD8A37),
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class MainGate extends ConsumerWidget {
  const MainGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Watch the authentication state first 🔐
    final authState = ref.watch(authProvider);

    // 2. Watch the active app mode state (Passenger vs Driver)
    final appMode = ref.watch(appModeProvider);

    return _getHomeWidget(authState, appMode);
  }

  // Helper method to decide what screen to render cleanly
  Widget _getHomeWidget(AuthState authState, AppMode appMode) {
    switch (authState.status) {
      case AuthStatus.checking:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));

      case AuthStatus.authenticated:
        // 🎉 User logged in! Split based on registered account role
        final role = authState.userRole?.toUpperCase();
        if (role == 'DRIVER') {
          return const DriverAuthGate();
        } else if (role == 'PASSENGER' || role == 'USER' || role == 'CUSTOMER') {
          return const HomeScreen();
        }

        // Fallback to active UI appMode toggle
        return appMode == AppMode.passenger
            ? const HomeScreen()
            : const DriverAuthGate();

      case AuthStatus.unauthenticated:
        // 🔐 Locked out! Show the role selection screen
        return const RoleSelectionScreen();
    }
  }
}
