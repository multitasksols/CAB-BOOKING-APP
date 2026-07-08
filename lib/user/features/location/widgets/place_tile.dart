import 'package:flutter/material.dart';
import '../models/place_model.dart';

class PlaceTile extends StatelessWidget {
  final PlaceModel place;
  final VoidCallback onTap;

  const PlaceTile({super.key, required this.place, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Parse primary title and secondary address segment out nicely
    final hasComma = place.name.contains(',');
    final mainTitle = hasComma
        ? place.name.split(',').first.trim()
        : place.name;
    final subtitleSegment = hasComma
        ? place.name.substring(place.name.indexOf(',') + 1).trim()
        : 'View route location';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on,
                color: Colors.black45,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Change Colors.blackDE to Colors.black87 on line 41
                  Text(
                    mainTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Colors.black87, // Fixed here!
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitleSegment,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                      height: 1.2,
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
