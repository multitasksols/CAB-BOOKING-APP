import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Ensure this path matches your project structure exactly
import 'package:cab_booking/user/features/home/home_provider.dart';

class DestinationSearch extends ConsumerWidget {
  final String pickupAddress;
  final String destinationAddress;
  final VoidCallback onPickupTap;
  final VoidCallback onDestinationTap;

  const DestinationSearch({
    super.key,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.onPickupTap,
    required this.onDestinationTap,
    required Color backgroundColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We watch the provider here to ensure the UI updates instantly when locations change
    final homeState = ref.watch(homeProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _SearchField(
            icon: Icons.location_on,
            iconColor: Colors.green, // Visual hint: green for starting point
            label: 'Pickup Location',
            text: homeState.pickup.isEmpty
                ? 'Where are you now?'
                : homeState.pickup,
            isPlaceholder: homeState.pickup.isEmpty,
            onTap: () async {
              // 1. Call your tap function (triggers your snackbar or opens a bottom sheet/screen)
              onPickupTap();

              // 2. EXAMPLE: If you navigate to a search screen that returns a string address:
              /*
              final selectedAddress = await Navigator.push<String>(
                context,
                MaterialPageRoute(builder: (_) => const LocationPickerScreen()),
              );
              
              if (selectedAddress != null) {
                // Update your Riverpod provider state
                ref.read(homeProvider.notifier).updatePickup(selectedAddress);
              }
              */
            },
          ),
          const SizedBox(height: 12),
          _SearchField(
            icon: Icons.flag,
            iconColor: Colors.redAccent, // Visual hint: red for destination
            label: 'Where to?',
            text: homeState.destination.isEmpty
                ? 'Enter destination address'
                : homeState.destination,
            isPlaceholder: homeState.destination.isEmpty,
            onTap: () async {
              onDestinationTap();

              // EXAMPLE: Same workflow for destination
              /*
              final selectedAddress = await Navigator.push<String>(
                context,
                MaterialPageRoute(builder: (_) => const LocationPickerScreen()),
              );
              
              if (selectedAddress != null) {
                ref.read(homeProvider.notifier).updateDestination(selectedAddress);
              }
              */
            },
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String text;
  final bool isPlaceholder;
  final VoidCallback onTap;

  const _SearchField({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.text,
    this.isPlaceholder = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50, // Soft background contrast
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow
                          .ellipsis, // Clean truncation for long addresses
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isPlaceholder
                            ? FontWeight.w400
                            : FontWeight.w600,
                        color: isPlaceholder
                            ? Colors.grey.shade400
                            : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.search, color: Colors.grey.shade400, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
