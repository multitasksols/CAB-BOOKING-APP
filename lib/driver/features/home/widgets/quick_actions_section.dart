import 'package:flutter/material.dart';
import 'package:cab_booking/driver/features/support/driver_support_screen.dart';
import 'quick_action_button.dart';

class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Quick Actions",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 18),

        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 1.55,
          children: [
            QuickActionButton(
              icon: Icons.account_balance_wallet_outlined,
              title: "Wallet",
              onTap: () {},
            ),

            QuickActionButton(
              icon: Icons.history_rounded,
              title: "Trip History",
              onTap: () {},
            ),

            QuickActionButton(
              icon: Icons.support_agent_rounded,
              title: "Support",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DriverSupportScreen(),
                  ),
                );
              },
            ),

            QuickActionButton(
              icon: Icons.person_outline_rounded,
              title: "Profile",
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }
}
