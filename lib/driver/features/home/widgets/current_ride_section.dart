import 'package:flutter/material.dart';

import '../models/driver_dashboard_model.dart';

class CurrentRideSection extends StatelessWidget {
  final CurrentRide ride;

  const CurrentRideSection({super.key, required this.ride});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFD8A37).withOpacity(.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.local_taxi, color: Color(0xFFFD8A37)),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Text(
                  "Current Ride",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  ride.status,
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          /// Passenger
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              radius: 28,
              backgroundColor: Color(0xFFFD8A37),
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(
              ride.passengerName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text("Passenger"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.call, color: Color(0xFFFD8A37)),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.message_outlined,
                    color: Color(0xFFFD8A37),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 30),

          _locationTile(
            icon: Icons.my_location,
            color: Colors.green,
            title: "Pickup",
            value: ride.pickupAddress,
          ),

          const SizedBox(height: 18),

          _locationTile(
            icon: Icons.location_on,
            color: Colors.red,
            title: "Destination",
            value: ride.destinationAddress,
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _infoCard(Icons.straighten, "Distance", "2.8 km"),
              ),
              const SizedBox(width: 12),
              Expanded(child: _infoCard(Icons.schedule, "ETA", "12 min")),
            ],
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFD8A37),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.navigation, color: Colors.white),
              label: const Text(
                "Continue Ride",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _locationTile({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color.withOpacity(.12),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFFD8A37)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(title, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}
