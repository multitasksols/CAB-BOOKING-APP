import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/driver_settings_provider.dart';
import 'screens/driver_change_password_screen.dart';
import '../../../user/features/auth/auth_provider.dart';
import 'package:cab_booking/app.dart';

class DriverSettingsScreen extends ConsumerWidget {
  const DriverSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(driverSettingsProvider);
    final notifier = ref.read(driverSettingsProvider.notifier);
    const accentColor = Color(0xFFFD8A37);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        scrolledUnderElevation: 0,
        title: const Text(
          "Driver Settings",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. RIDE PREFERENCES SECTION
            _buildSectionHeader("Ride Preferences"),
            _buildCard(
              children: [
                SwitchListTile.adaptive(
                  activeColor: accentColor,
                  secondary: const Icon(Icons.flash_on_rounded, color: accentColor),
                  title: const Text(
                    "Auto-Accept Rides",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: const Text(
                    "Automatically accept nearby trip requests without manual tap",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  value: settings.autoAcceptRides,
                  onChanged: (val) => notifier.toggleAutoAccept(val),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.radar_rounded, color: accentColor, size: 22),
                              SizedBox(width: 14),
                              Text(
                                "Search Distance Radius",
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ],
                          ),
                          Text(
                            "${settings.maxSearchRadiusKm.toInt()} km",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        activeColor: accentColor,
                        inactiveColor: accentColor.withValues(alpha: 0.2),
                        min: 5,
                        max: 50,
                        divisions: 9,
                        value: settings.maxSearchRadiusKm,
                        onChanged: (val) => notifier.setSearchRadius(val),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile.adaptive(
                  activeColor: accentColor,
                  secondary: const Icon(Icons.payments_rounded, color: Colors.green),
                  title: const Text(
                    "Accept Cash Rides",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: const Text(
                    "Receive job offers where passengers pay cash at completion",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  value: settings.acceptCashPayments,
                  onChanged: (val) => notifier.toggleAcceptCash(val),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 2. NAVIGATION & VOICE SECTION
            _buildSectionHeader("Navigation & Voice Guidance"),
            _buildCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.map_rounded, color: Colors.blue),
                  title: const Text(
                    "Navigation Map App",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: Text(
                    settings.navigationApp,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () => _showNavigationAppPicker(context, settings, notifier),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile.adaptive(
                  activeColor: accentColor,
                  secondary: const Icon(Icons.record_voice_over_rounded, color: Colors.purple),
                  title: const Text(
                    "Turn-by-Turn Voice Alerts",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: const Text(
                    "Announce turn directions and arrival cues aloud",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  value: settings.voiceGuidanceEnabled,
                  onChanged: (val) => notifier.toggleVoiceGuidance(val),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 3. SOUNDS & NOTIFICATIONS SECTION
            _buildSectionHeader("Alerts & Notifications"),
            _buildCard(
              children: [
                SwitchListTile.adaptive(
                  activeColor: accentColor,
                  secondary: const Icon(Icons.volume_up_rounded, color: accentColor),
                  title: const Text(
                    "New Ride Request Sound Alert",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: const Text(
                    "Play loud audio alert when a ride is assigned",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  value: settings.newRideSoundAlert,
                  onChanged: (val) => notifier.toggleNewRideSoundAlert(val),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.music_note_rounded, color: Colors.amber),
                  title: const Text(
                    "Alert Ringtone Sound",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: Text(
                    settings.alertRingtone,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () => _showRingtonePicker(context, settings, notifier),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 4. SAFETY & SECURITY SECTION
            _buildSectionHeader("Account & Security"),
            _buildCard(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_rounded, color: Colors.indigo),
                  title: const Text(
                    "Change Password",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: const Text(
                    "Update your current driver account password",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DriverChangePasswordScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile.adaptive(
                  activeColor: accentColor,
                  secondary: const Icon(Icons.speed_rounded, color: Colors.redAccent),
                  title: const Text(
                    "Speed Limit Warnings",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  subtitle: const Text(
                    "Show alert when exceeding road speed limits",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  value: settings.speedWarningEnabled,
                  onChanged: (val) => notifier.toggleSpeedWarning(val),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // 5. LOGOUT BUTTON
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const MainGate()),
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                label: const Text(
                  "Log Out Driver Account",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  void _showNavigationAppPicker(
      BuildContext context, DriverSettingsState state, DriverSettingsNotifier notifier) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Select Navigation Map App",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...['Google Maps', 'Waze', 'In-App Navigation'].map((app) {
                return RadioListTile<String>(
                  activeColor: const Color(0xFFFD8A37),
                  title: Text(app),
                  value: app,
                  groupValue: state.navigationApp,
                  onChanged: (val) {
                    if (val != null) {
                      notifier.setNavigationApp(val);
                      Navigator.pop(context);
                    }
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showRingtonePicker(
      BuildContext context, DriverSettingsState state, DriverSettingsNotifier notifier) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Select Ride Request Ringtone",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...['Chime', 'Horn', 'Bell'].map((ringtone) {
                return RadioListTile<String>(
                  activeColor: const Color(0xFFFD8A37),
                  title: Text(ringtone),
                  value: ringtone,
                  groupValue: state.alertRingtone,
                  onChanged: (val) {
                    if (val != null) {
                      notifier.setAlertRingtone(val);
                      Navigator.pop(context);
                    }
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
