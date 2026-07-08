import 'package:flutter/material.dart';

import 'widgets/setting_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;

  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),

      appBar: AppBar(
        title: const Text("Settings"),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 22,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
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

            SettingTile(
              icon: Icons.notifications_outlined,

              title: "Notifications",

              subtitle: "Receive ride updates and offers",

              trailing: Switch(
                value: notifications,

                activeColor: const Color(0xFFFD8A37),

                onChanged: (value) {
                  setState(() {
                    notifications = value;
                  });
                },
              ),
            ),

            SettingTile(
              icon: Icons.dark_mode_outlined,

              title: "Dark Mode",

              subtitle: "Change app appearance",

              trailing: Switch(
                value: darkMode,

                activeColor: const Color(0xFFFD8A37),

                onChanged: (value) {
                  setState(() {
                    darkMode = value;
                  });
                },
              ),
            ),

            SettingTile(
              icon: Icons.language,

              title: "Language",

              subtitle: "English",

              onTap: () {
                _showLanguageDialog(context);
              },
            ),

            SettingTile(
              icon: Icons.privacy_tip_outlined,

              title: "Privacy Policy",

              onTap: () {
                // Open privacy page
              },
            ),

            SettingTile(
              icon: Icons.description_outlined,

              title: "Terms & Conditions",

              onTap: () {
                // Open terms page
              },
            ),

            SettingTile(
              icon: Icons.info_outline,

              title: "About App",

              subtitle: "Version 1.0.0",

              onTap: () {
                _showAboutDialog(context);
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Select Language"),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              ListTile(
                title: const Text("English"),

                onTap: () {
                  Navigator.pop(context);
                },
              ),

              ListTile(
                title: const Text("Urdu"),

                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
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
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }
}
