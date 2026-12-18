import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart';
import 'package:cab_booking/user/features/profile/profile_provider.dart';
import 'package:cab_booking/driver/features/wallet/driver_wallet_screen.dart';
import 'package:cab_booking/driver/features/settings/driver_settings_screen.dart';
import 'package:cab_booking/driver/features/support/driver_support_screen.dart';
import 'package:cab_booking/app.dart';
import 'dart:io';

class DriverDrawer extends ConsumerWidget {
  final int currentIndex;
  final Function(int)? onTabSelected;

  const DriverDrawer({
    super.key,
    this.currentIndex = 0,
    this.onTabSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final profile = ref.watch(profileProvider).profile;

    final userName = profile.name.isNotEmpty ? profile.name : (auth.userName?.isNotEmpty == true ? auth.userName! : 'Adnan Khan');
    final userPhone = profile.phone.isNotEmpty ? profile.phone : (auth.userPhone?.isNotEmpty == true ? auth.userPhone! : '+92 300 1234567');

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
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Profile Header matching design
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              bottom: 25,
              left: 20,
              right: 20,
            ),
            decoration: const BoxDecoration(color: Color(0xFFFD8A37)),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  backgroundImage: imageProvider ?? const AssetImage('assets/images/app_logo.jpeg'),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        userPhone,
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: const [
                          Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                          SizedBox(width: 4),
                          Text(
                            "4.7",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Menu List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildDrawerTile(
                  icon: Icons.home_rounded,
                  title: "Home",
                  isSelected: currentIndex == 0,
                  onTap: () {
                    Navigator.pop(context);
                    if (onTabSelected != null) onTabSelected!(0);
                  },
                ),
                _buildDrawerTile(
                  icon: Icons.directions_car_rounded,
                  title: "My Trips",
                  isSelected: currentIndex == 1,
                  onTap: () {
                    Navigator.pop(context);
                    if (onTabSelected != null) onTabSelected!(1);
                  },
                ),
                _buildDrawerTile(
                  icon: Icons.bar_chart_rounded,
                  title: "Earnings",
                  isSelected: currentIndex == 2,
                  onTap: () {
                    Navigator.pop(context);
                    if (onTabSelected != null) onTabSelected!(2);
                  },
                ),
                _buildDrawerTile(
                  icon: Icons.account_balance_wallet_rounded,
                  title: "Wallet",
                  isSelected: false,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DriverWalletScreen()),
                    );
                  },
                ),
                _buildDrawerTile(
                  icon: Icons.person_rounded,
                  title: "Profile",
                  isSelected: currentIndex == 3,
                  onTap: () {
                    Navigator.pop(context);
                    if (onTabSelected != null) onTabSelected!(3);
                  },
                ),
                _buildDrawerTile(
                  icon: Icons.support_agent_rounded,
                  title: "Support",
                  isSelected: false,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DriverSupportScreen()),
                    );
                  },
                ),
                _buildDrawerTile(
                  icon: Icons.settings_rounded,
                  title: "Settings",
                  isSelected: false,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DriverSettingsScreen()),
                    );
                  },
                ),
                const Divider(height: 1, indent: 20, endIndent: 20),
                _buildDrawerTile(
                  icon: Icons.logout_rounded,
                  title: "Logout",
                  isSelected: false,
                  isDestructive: true,
                  onTap: () async {
                    Navigator.pop(context);
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const MainGate()),
                        (route) => false,
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          /*
          // Passenger mode button (REMOVED)
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ref.read(appModeProvider.notifier).switchToPassenger();
                  },
                  icon: const Icon(Icons.swap_horiz_rounded, color: Colors.white),
                  label: const Text(
                    "Passenger Mode",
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
    );
  }

  Widget _buildDrawerTile({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final activeOrange = const Color(0xFFFD8A37);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? activeOrange.withOpacity(0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        dense: true,
        leading: Icon(
          icon,
          color: isSelected
              ? activeOrange
              : (isDestructive ? Colors.redAccent : Colors.grey.shade600),
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? activeOrange
                : (isDestructive ? Colors.redAccent : Colors.black87),
            fontSize: 14.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
