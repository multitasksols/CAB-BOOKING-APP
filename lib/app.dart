import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import your home screens
import 'package:cab_booking/user/features/home/home_screen.dart';
import 'package:cab_booking/driver/features/home/driver_home_screen.dart';

// Import your app mode provider file (Adjust path to where you saved it)
import 'package:cab_booking/app_mode_provider.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the active app mode state (Passenger vs Driver)
    final appMode = ref.watch(appModeProvider);

    return MaterialApp(
      title: 'Cab Booking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFD8A37),
          primary: const Color(0xFFFD8A37),
        ),
        useMaterial3: true,
      ),
      // Dynamically load the correct home screen layout base based on mode state
      home: appMode == AppMode.passenger
          ? const HomeScreen()
          : const DriverHomeScreen(),
    );
  }
}
