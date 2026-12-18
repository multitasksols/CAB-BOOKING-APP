import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/app_mode_provider.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart';
import 'package:cab_booking/driver/features/profile/providers/driver_profile_provider.dart';
import 'package:cab_booking/driver/features/register_driver/driver_register_screen.dart';
import 'package:cab_booking/driver/features/home/driver_home_screen.dart';
import 'package:cab_booking/user/features/support/support_screen.dart';

class DriverAuthGate extends ConsumerStatefulWidget {
  const DriverAuthGate({super.key});

  @override
  ConsumerState<DriverAuthGate> createState() => _DriverAuthGateState();
}

class _DriverAuthGateState extends ConsumerState<DriverAuthGate> {
  @override
  void initState() {
    super.initState();
    // Load the driver profile when driver mode is entered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(driverProfileProvider.notifier).loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(driverProfileProvider);
    const accentColor = Color(0xFFFD8A37);

    // 1. Loading State
    if (profileState.isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF1B1B2F),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.45),
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(10),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/app_logo.jpeg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              ),
              const SizedBox(height: 16),
              const Text(
                "Validating Driver Profile...",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 2. Error State (excluding 404 / NOT_REGISTERED handled in profileState)
    if (profileState.error != null &&
        profileState.profile.status == 'NOT_REGISTERED' &&
        profileState.profile.registered == false) {
      // Allow error but display registration screen if not registered
    } else if (profileState.error != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  color: Colors.redAccent,
                  size: 80,
                ),
                const SizedBox(height: 24),
                const Text(
                  "Connection Failed",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  profileState.error ?? "Could not communicate with driver backend.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(driverProfileProvider.notifier).loadProfile();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Retry Connection",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    ref.read(appModeProvider.notifier).switchToPassenger();
                  },
                  child: const Text(
                    "Switch to Passenger Mode",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final profile = profileState.profile;

    // 3. Driver status checks (Registration flow bypassed)
    if (!profile.registered || profile.status == 'NOT_REGISTERED' || profile.status == 'PROFILE_INCOMPLETE') {
      return const DriverHomeScreen();
    }

    // State 3: Documents submitted and waiting for approval
    if (profile.status == 'PENDING') {
      return _buildStatusScreen(
        context,
        icon: Icons.hourglass_empty_rounded,
        iconColor: accentColor,
        title: "Under Review",
        message: "Your documents are under review. We'll notify you once approved.",
        showExitButtons: true,
      );
    }

    // State 4: Documents rejected
    if (profile.status == 'REJECTED') {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.cancel_outlined,
                  color: Colors.redAccent,
                  size: 80,
                ),
                const SizedBox(height: 24),
                const Text(
                  "Documents Rejected",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "REJECTION REASON:",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        profile.rejectionReason ?? "Some documents did not meet our verification standards. Please upload clear, valid documentation.",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red.shade900,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate back to register flow to upload again
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DriverRegisterScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      "Upload Again",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        ref.read(appModeProvider.notifier).switchToPassenger();
                      },
                      icon: const Icon(Icons.swap_horiz_rounded, color: Colors.grey),
                      label: const Text(
                        "Passenger Mode",
                        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                      child: VerticalDivider(color: Colors.grey),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        await ref.read(authProvider.notifier).logout();
                        ref.read(appModeProvider.notifier).switchToPassenger();
                      },
                      icon: const Icon(Icons.logout_rounded, color: Colors.grey),
                      label: const Text(
                        "Log Out",
                        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    // State 5: Driver suspended
    if (profile.status == 'SUSPENDED') {
      return _buildStatusScreen(
        context,
        icon: Icons.gavel_rounded,
        iconColor: Colors.amber.shade700,
        title: "Account Suspended",
        message: "Your driver account is currently suspended. Please contact our support team for resolution details.",
        supportAction: true,
      );
    }

    // State 6: Driver blocked
    if (profile.status == 'BLOCKED') {
      return _buildStatusScreen(
        context,
        icon: Icons.block_flipped,
        iconColor: Colors.red.shade700,
        title: "Account Blocked",
        message: "This account has been blocked by administration. If you believe this is an error, contact support.",
        supportAction: true,
      );
    }

    // State 7: Fully approved
    if (profile.status == 'APPROVED') {
      return const DriverHomeScreen();
    }

    // Default Fallback
    return const DriverHomeScreen();
  }

  Widget _buildStatusScreen(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    bool showExitButtons = false,
    bool supportAction = false,
  }) {
    const accentColor = Color(0xFFFD8A37);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: iconColor,
                size: 85,
              ),
              const SizedBox(height: 28),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 36),
              if (supportAction) ...[
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SupportScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.support_agent_rounded),
                    label: const Text(
                      "Contact Support",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      ref.read(appModeProvider.notifier).switchToPassenger();
                    },
                    icon: const Icon(Icons.swap_horiz_rounded, color: Colors.grey),
                    label: const Text(
                      "Passenger Mode",
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                    child: VerticalDivider(color: Colors.grey),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await ref.read(authProvider.notifier).logout();
                      ref.read(appModeProvider.notifier).switchToPassenger();
                    },
                    icon: const Icon(Icons.logout_rounded, color: Colors.grey),
                    label: const Text(
                      "Log Out",
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
