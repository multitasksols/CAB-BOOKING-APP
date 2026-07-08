import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Screens
import 'package:cab_booking/user/features/history/history_screen.dart';
import 'package:cab_booking/user/features/notifications/notification_screen.dart';
import 'package:cab_booking/user/features/profile/profile_screen.dart';
import 'package:cab_booking/user/features/settings/settings_screen.dart';
import 'package:cab_booking/user/features/support/support_screen.dart';

// Elements & Custom Buttons
import 'widgets/drawer_header.dart';
import 'widgets/drawer_tile.dart';

// State Provider
import 'package:cab_booking/app_mode_provider.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      width: MediaQuery.of(context).size.width * .82,
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            /// PROFILE HEADER
            DrawerHeaderWidget(
              name: "Muhammad Ali",
              city: "Lahore",
              imageUrl: null,
              onTap: () {
                Navigator.pop(context); // Close drawer before navigation
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),

            const Divider(height: 1),

            /// MENU ITEMS
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  DrawerTile(
                    icon: Icons.history,
                    title: "Request History",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HistoryScreen(),
                        ),
                      );
                    },
                  ),

                  DrawerTile(
                    icon: Icons.local_shipping_outlined,
                    title: "Couriers",
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Navigate to Couriers flow
                    },
                  ),

                  DrawerTile(
                    icon: Icons.route_outlined,
                    title: "City to City",
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Navigate to Inter-city flow
                    },
                  ),

                  DrawerTile(
                    icon: Icons.notifications_none,
                    title: "Notifications",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationScreen(),
                        ),
                      );
                    },
                  ),

                  DrawerTile(
                    icon: Icons.settings_outlined,
                    title: "Settings",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),

                  DrawerTile(
                    icon: Icons.support_agent,
                    title: "Support",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SupportScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            /// DRIVER MODE SWITCH ACTION AT THE BOTTOM
            SafeArea(
              top: false,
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
                      Navigator.pop(context); // Close drawer smoothly
                      // Switch State to Driver Mode
                      ref.read(appModeProvider.notifier).switchToDriver();
                    },
                    icon: const Icon(
                      Icons.drive_eta_rounded,
                      color: Colors.white,
                    ),
                    label: const Text(
                      "Driver Mode",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFD8A37),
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
      ),
    );
  }
}
