import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_provider.dart';
import 'payment_methods_screen.dart';
import 'saved_places_screen.dart';
import 'account_security_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_screen.dart';
import 'widgets/setting_tile.dart';

const Color kAccentOrange = Color(0xFFFD8A37);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),
      appBar: AppBar(
        title: const Text("Settings"),
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 22,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),

            const _SectionHeader(title: "Ride Preferences"),

            SettingTile(
              icon: Icons.notifications_outlined,
              title: "Notifications",
              subtitle: "Receive ride updates and offers",
              trailing: Switch(
                value: settings.notificationsEnabled,
                activeThumbColor: kAccentOrange,
                onChanged: settingsNotifier.setNotificationsEnabled,
              ),
            ),

            const SizedBox(height: 8),
            const _SectionHeader(title: "Payments & Trips"),

            SettingTile(
              icon: Icons.payment_outlined,
              title: "Payment Methods",
              subtitle: "Manage saved cards",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
              ),
            ),

            SettingTile(
              icon: Icons.bookmark_border,
              title: "Saved Places",
              subtitle: "Home, work & favorites",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SavedPlacesScreen()),
              ),
            ),

            const SizedBox(height: 8),
            const _SectionHeader(title: "Safety & Account"),

            SettingTile(
              icon: Icons.security_outlined,
              title: "Account & Security",
              subtitle: "Password, delete account",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AccountSecurityScreen(),
                ),
              ),
            ),

            const SizedBox(height: 8),
            const _SectionHeader(title: "About"),

            SettingTile(
              icon: Icons.privacy_tip_outlined,
              title: "Privacy Policy",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
              ),
            ),

            SettingTile(
              icon: Icons.description_outlined,
              title: "Terms & Conditions",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TermsScreen()),
              ),
            ),

            SettingTile(
              icon: Icons.info_outline,
              title: "About App",
              subtitle: "Version 1.0.0",
              onTap: () => _showAboutDialog(context),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Cab Booking App"),
          content: const Text("Your trusted ride partner.\n\nVersion 1.0.0"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade500,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
