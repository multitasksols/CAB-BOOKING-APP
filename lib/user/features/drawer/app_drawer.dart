import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Screens
import 'package:cab_booking/user/features/history/history_screen.dart';
import 'package:cab_booking/user/features/location/location_search_screen.dart';
import 'package:cab_booking/user/features/notifications/notification_screen.dart';
import 'package:cab_booking/user/features/profile/profile_screen.dart';
import 'package:cab_booking/user/features/registration/school_transport_form_screen.dart';
import 'package:cab_booking/user/features/settings/settings_screen.dart';
import 'package:cab_booking/user/features/support/support_screen.dart';
import 'package:cab_booking/user/features/tracking/booking_tracking_screen.dart';
import 'package:cab_booking/user/features/tracking/active_ride_provider.dart';
import 'package:cab_booking/user/features/notifications/providers/notification_provider.dart';

// Elements & Custom Buttons
import 'widgets/drawer_tile.dart';

// State Provider
import 'dart:io';
import 'package:cab_booking/app_mode_provider.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart';
import 'package:cab_booking/user/features/profile/profile_provider.dart';

class AppDrawer extends ConsumerStatefulWidget {
  const AppDrawer({super.key});

  @override
  ConsumerState<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends ConsumerState<AppDrawer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(profileProvider.notifier).fetchProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeBookingId = ref.watch(activeRideProvider);
    final hasActiveRide = activeBookingId != null && activeBookingId.isNotEmpty;

    final auth = ref.watch(authProvider);
    final profile = ref.watch(profileProvider).profile;
    final userName = profile.name.isNotEmpty
        ? profile.name
        : (auth.userName?.isNotEmpty == true
            ? auth.userName!
            : (auth.userEmail?.isNotEmpty == true ? auth.userEmail! : 'Guest'));

    ImageProvider? imageProvider;
    if (profile.image != null && profile.image!.isNotEmpty) {
      if (profile.image!.startsWith('http')) {
        imageProvider = NetworkImage(profile.image!);
      } else if (profile.image!.startsWith('/')) {
        imageProvider = NetworkImage('https://sydneysilvertaxicabs.com.au${profile.image}');
      } else {
        imageProvider = FileImage(File(profile.image!));
      }
    }

    return Drawer(
      width: MediaQuery.of(context).size.width * .82,
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            /// PROFILE HEADER — orange banner like the driver drawer
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.only(
                  top: 20,
                  bottom: 25,
                  left: 20,
                  right: 20,
                ),
                decoration: const BoxDecoration(color: Color(0xFFFD8A37)),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.white,
                      backgroundImage: imageProvider,
                      child: imageProvider == null
                          ? const Icon(
                              Icons.person,
                              size: 40,
                              color: Color(0xFFFD8A37),
                            )
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      userName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.phone.isNotEmpty
                          ? profile.phone
                          : (auth.userPhone?.isNotEmpty == true ? auth.userPhone! : 'Passenger'),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),

            const Divider(height: 1),

            /// MENU ITEMS
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  // 🎯 TESTING: Commented out the visibility condition temporarily
                  // to verify if code-stripping or state mismatch is removing this tile.
                  // if (hasActiveRide)
                  DrawerTile(
                    icon: Icons.pin_drop_outlined,
                    title: "Track Driver",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingTrackingScreen(
                            // Fallback to empty string if null during your direct tile test
                            bookingId: activeBookingId ?? '',
                          ),
                        ),
                      );
                    },
                  ),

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
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LocationSearchScreen(
                            isPickup: false,
                            serviceIndex: 2,
                            serviceName: "Courier",
                            serviceSubtitle: "Book a courier delivery",
                          ),
                        ),
                      );
                    },
                  ),

                  DrawerTile(
                    icon: Icons.route_outlined,
                    title: "School Transport",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SchoolTransportFormScreen(),
                        ),
                      );
                    },
                  ),

                  DrawerTile(
                    icon: Icons.notifications_none,
                    title: "Notifications",
                    onTap: () {
                      Navigator.pop(context);
                      // Mark all notifications as read locally
                      ref.read(notificationProvider.notifier).markAllAsRead();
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

            /*
            /// DRIVER MODE SWITCH ACTION AT THE BOTTOM (REMOVED)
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
                      Navigator.pop(context);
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
            */
          ],
        ),
      ),
    );
  }
}
