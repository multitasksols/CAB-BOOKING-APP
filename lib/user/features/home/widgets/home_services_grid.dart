import 'package:flutter/material.dart';
import '../home_screen.dart'; // Adjust path based on your exact structure
import 'ride_option_tile.dart';

class HomeServicesGrid extends StatelessWidget {
  final List<RideOption> rideOptions;
  final int? selectedRideIndex;
  final ValueChanged<int> onRideSelected;

  const HomeServicesGrid({
    super.key,
    required this.rideOptions,
    required this.selectedRideIndex,
    required this.onRideSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F8F8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        height: 220,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 2,
              child: RideOptionTile(
                title: rideOptions[0].title,
                subtitle: rideOptions[0].subtitle,
                image: rideOptions[0].image,
                selected: selectedRideIndex == 0,
                onTap: () => onRideSelected(0),
                large: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Expanded(
                    child: RideOptionTile(
                      title: rideOptions[1].title,
                      subtitle: "",
                      image: rideOptions[1].image,
                      selected: selectedRideIndex == 1,
                      onTap: () => onRideSelected(1),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: RideOptionTile(
                      title: rideOptions[2].title,
                      subtitle: "",
                      image: rideOptions[2].image,
                      selected: selectedRideIndex == 2,
                      onTap: () => onRideSelected(2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
