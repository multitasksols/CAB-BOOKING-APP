import 'package:flutter/material.dart';

import '../models/driver_dashboard_model.dart';
import 'stats_card.dart';

class StatsSection extends StatelessWidget {
  final DashboardStats stats;

  const StatsSection({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            StatsCard(
              title: "Today's Trips",
              value: stats.todayTrips.toString(),
              icon: Icons.route,
            ),
            const SizedBox(width: 12),
            StatsCard(
              title: "Today's Earnings",
              value: "PKR ${stats.todayEarnings.toStringAsFixed(0)}",
              icon: Icons.payments_outlined,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            StatsCard(
              title: "Wallet",
              value: "PKR ${stats.walletBalance.toStringAsFixed(0)}",
              icon: Icons.account_balance_wallet_outlined,
            ),
            const SizedBox(width: 12),
            StatsCard(
              title: "Completed",
              value: stats.completedTrips.toString(),
              icon: Icons.check_circle_outline,
            ),
          ],
        ),
      ],
    );
  }
}
