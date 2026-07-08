import 'package:flutter/material.dart';

class WaitingForRideSection extends StatelessWidget {
  final bool isOnline;

  const WaitingForRideSection({super.key, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isOnline ? Colors.green.shade50 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            isOnline ? Icons.local_taxi : Icons.power_settings_new,
            size: 55,
            color: isOnline ? Colors.green : Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            isOnline ? "Waiting for ride requests..." : "You are offline",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 8),
          Text(
            isOnline
                ? "Stay online to receive nearby ride requests."
                : "Turn on your availability to start receiving rides.",
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
