import 'package:flutter/material.dart';
import '../models/ride_model.dart';

class RideCard extends StatelessWidget {
  final RideModel ride;

  const RideCard({super.key, required this.ride});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Text(
                ride.status.toUpperCase(),

                style: TextStyle(
                  color: ride.status == "completed" ? Colors.green : Colors.red,

                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                "AUD ${ride.fare % 1 == 0 ? ride.fare.toInt() : ride.fare.toStringAsFixed(2)}",

                style: const TextStyle(
                  fontWeight: FontWeight.bold,

                  fontSize: 16,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          _location(Icons.location_on, ride.pickup),

          const SizedBox(height: 8),

          _location(Icons.flag, ride.destination),

          const SizedBox(height: 12),

          Row(
            children: [
              Text(ride.distance, style: const TextStyle(color: Colors.grey)),

              const Spacer(),

              Text(ride.date, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _location(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFFFD8A37)),

        const SizedBox(width: 8),

        Expanded(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
