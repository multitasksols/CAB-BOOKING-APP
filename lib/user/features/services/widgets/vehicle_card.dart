import 'package:cab_booking/user/features/services/service_provider.dart';
import 'package:flutter/material.dart';
import 'package:cab_booking/user/features/services/widgets/fare_chip.dart';

class VehicleCard extends StatelessWidget {
  // FIXED: Changed type from VehicleOption to BackendVehicle to match your updated provider data structure
  final BackendVehicle vehicle;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? accentColor.withOpacity(.08) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? accentColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            /// Vehicle Network Image Icon Loader Layer
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(.12),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(6),
              // FIXED: Fetches the image avatar from the live Render uploads folder structure
              child: Image.network(
                'https://sydneysilvertaxicabs.com.au${vehicle.imageUrl}',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  vehicle.serviceType.toLowerCase().contains('vip')
                      ? Icons.stars
                      : Icons.directions_car,
                  color: accentColor,
                  size: 24,
                ),
              ),
            ),

            const SizedBox(width: 12),

            /// Details Layout Metrics Panel
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // FIXED: Maps to vehicle.name from backend payload
                  Text(
                    vehicle.serviceType,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      // FIXED: Displays passenger threshold limits instead of hardcoded strings
                      FareChip(
                        icon: Icons.person_outline,
                        text: "Max: ${vehicle.capacity}",
                      ),
                      // FIXED: Maps baseFare directly to pricing label formats
                      FareChip(
                        icon: Icons.payments_outlined,
                        text: "AUD ${vehicle.baseFare.toStringAsFixed(0)} base",
                        color: Colors.green,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            /// Selection Circle Checkmark Action Anchor
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? accentColor : Colors.transparent,
                border: Border.all(
                  color: isSelected ? accentColor : Colors.grey,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
