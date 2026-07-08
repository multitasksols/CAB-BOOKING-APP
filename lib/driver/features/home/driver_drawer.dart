import 'package:cab_booking/driver/features/register_driver/driver_register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Screens
import 'package:cab_booking/driver/features/profile/driver_profile_screen.dart';

// State Provider
import 'package:cab_booking/app_mode_provider.dart';

class DriverDrawer extends ConsumerWidget {
  const DriverDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          /// Header - Top SafeArea removed here to let the orange background fill the status bar
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top:
                  MediaQuery.of(context).padding.top +
                  20, // Adapts to status bar height dynamically
              bottom: 25,
              left: 20,
              right: 20,
            ),
            decoration: const BoxDecoration(color: Color(0xFFFD8A37)),
            child: const Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Color(0xFFFD8A37)),
                ),
                SizedBox(height: 14),
                Text(
                  "Muhammad Ali",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text("Toyota Corolla", style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),

          /// Scrollable Tiles Area - Prevents screen height layout crashes completely
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _drawerTile(context, Icons.home_rounded, "Home", () {}),
                _drawerTile(context, Icons.person_outline, "Profile", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DriverProfileScreen(),
                    ),
                  );
                }),
                _drawerTile(
                  context,
                  Icons.account_balance_wallet_outlined,
                  "Wallet",
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DriverRegisterScreen(),
                      ),
                    );
                  },
                ),
                _drawerTile(context, Icons.history, "Ride History", () {}),
                _drawerTile(context, Icons.bar_chart, "Earnings", () {}),
                _drawerTile(
                  context,
                  Icons.notifications_outlined,
                  "Notifications",
                  () {},
                ),
                _drawerTile(
                  context,
                  Icons.settings_outlined,
                  "Settings",
                  () {},
                ),
                _drawerTile(context, Icons.support_agent, "Support", () {}),
              ],
            ),
          ),

          /// Bottom Static Action Section
          const Divider(height: 1),
          SafeArea(
            top:
                false, // Ensures bottom system navigation bars do not clip the padding
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context); // Closes the drawer smoothly
                    // Switch state to Passenger Mode
                    ref.read(appModeProvider.notifier).switchToPassenger();
                  },
                  icon: const Icon(
                    Icons.swap_horiz_rounded,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "Passenger Mode",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(
                      0xFFFD8A37,
                    ), // Solid Orange Background
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFFD8A37)),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: Colors.grey,
      ),
      onTap: () {
        Navigator.pop(context); // Auto-closes drawer smoothly
        onTap();
      },
    );
  }
}
