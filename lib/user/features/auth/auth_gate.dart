// lib/user/features/auth/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/user/features/home/home_screen.dart';
import 'auth_provider.dart';
import 'login_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 🎯 Watch the authentication state live
    final authState = ref.watch(authProvider);

    switch (authState.status) {
      case AuthStatus.checking:
        // Show a loading indicator while checking for a saved local token
        return const Scaffold(body: Center(child: CircularProgressIndicator()));

      case AuthStatus.authenticated:
        // 🎉 User is logged in! Return your main app interface
        return const HomeScreen();

      case AuthStatus.unauthenticated:
      default:
        // 🔐 User is not logged in. Return the Login Screen
        return const LoginScreen();
    }
  }
}
