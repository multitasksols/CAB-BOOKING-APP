import 'package:flutter/material.dart';

class ServiceAppBar extends StatelessWidget {
  final String serviceName;
  final String serviceSubtitle;
  final String pickupAddress;
  final String destinationAddress;
  final Color accentColor;
  final IconData serviceIcon;

  const ServiceAppBar({
    super.key,
    required this.serviceName,
    required this.serviceSubtitle,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.accentColor,
    required this.serviceIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        children: [
          /// Service Info
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(serviceIcon, color: accentColor, size: 30),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serviceName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      serviceSubtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          /// Pickup & Destination Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.my_location,
                      color: Colors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        pickupAddress,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.only(left: 9, top: 6, bottom: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 2,
                        height: 22,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                ),

                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.red, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        destinationAddress,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
