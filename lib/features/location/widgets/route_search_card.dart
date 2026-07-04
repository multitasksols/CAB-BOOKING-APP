import 'package:flutter/material.dart';

class CustomRouteSearchCard extends StatelessWidget {
  final TextEditingController pickupController;
  final TextEditingController destinationController;
  final bool isPickupActive;
  final VoidCallback onPickupMapTap;
  final VoidCallback onDestinationMapTap;
  final ValueChanged<String> onPickupChanged;
  final ValueChanged<String> onDestinationChanged;
  final VoidCallback onPickupFocused;
  final VoidCallback onDestinationFocused;

  const CustomRouteSearchCard({
    super.key,
    required this.pickupController,
    required this.destinationController,
    required this.isPickupActive,
    required this.onPickupChanged,
    required this.onDestinationChanged,
    required this.onPickupFocused,
    required this.onDestinationFocused,
    required this.onPickupMapTap,
    required this.onDestinationMapTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 1. "From" Segment Row Box (Pickup)
        GestureDetector(
          onTap: onPickupFocused,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isPickupActive ? Colors.white : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isPickupActive ? Colors.black : Colors.transparent,
                width: 1.8,
              ),
            ),
            child: Row(
              children: [
                // Left hand waving icon / indicator
                SizedBox(
                  width: 26,
                  height: 26,
                  child: Image.asset(
                    'assets/images/pickup_marker.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.accessibility_new,
                      color: Colors.black87,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Stacked labels text configuration
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "From",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 1),
                      IgnorePointer(
                        ignoring: !isPickupActive,
                        child: TextField(
                          controller: pickupController,
                          onChanged: onPickupChanged,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Trailing Mini Map Shortcut Graphic
                GestureDetector(
                  onTap: onPickupMapTap,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Stack(
                        children: [
                          // Base road network background graphic layer
                          Positioned.fill(
                            child: Image.asset(
                              'assets/images/mini_map_bg.png', // <-- Base grid roadmap pattern image asset
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(color: Colors.grey.shade200),
                            ),
                          ),
                          // Drop a clean localized location pin explicitly directly in center layer
                          Center(
                            child: Image.asset(
                              'assets/images/blue_pin.png', // <-- Blue location marker overlay asset
                              width: 14,
                              height: 14,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.location_on,
                                    color: Colors.blue,
                                    size: 16,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        // 2. "To" Segment Row Box (Destination)
        GestureDetector(
          onTap: onDestinationFocused,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: !isPickupActive ? Colors.white : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: !isPickupActive ? Colors.black : Colors.transparent,
                width: 1.8,
              ),
            ),
            child: Row(
              children: [
                // Left explicit Search magnifying lens icon
                const Icon(Icons.search, color: Colors.black87, size: 24),
                const SizedBox(width: 12),

                // Stacked labels text configuration
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "To",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 1),
                      IgnorePointer(
                        ignoring: isPickupActive,
                        child: TextField(
                          controller: destinationController,
                          onChanged: onDestinationChanged,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Trailing Mini Map Shortcut Graphic
                GestureDetector(
                  onTap: onDestinationMapTap,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Image.asset(
                              'assets/images/mini_map_bg.png',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(color: Colors.grey.shade200),
                            ),
                          ),
                          Center(
                            child: Image.asset(
                              'assets/images/blue_pin.png',
                              width: 14,
                              height: 14,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.location_on,
                                    color: Colors.blue,
                                    size: 16,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
