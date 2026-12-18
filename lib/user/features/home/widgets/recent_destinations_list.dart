import 'package:flutter/material.dart';
import '../../location/recent_places/recent_place.dart';

class RecentDestinationsList extends StatelessWidget {
  final List<RecentPlace> places;
  final ValueChanged<RecentPlace> onPlaceTap;

  const RecentDestinationsList({
    super.key,
    required this.places,
    required this.onPlaceTap,
  });

  @override
  Widget build(BuildContext context) {
    if (places.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            "Recent Destinations",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        ...places.map(
          (place) => Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            color: Colors.grey.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xffF3F3F3),
                child: Icon(Icons.history),
              ),
              title: Text(place.title),
              subtitle: Text(
                place.address,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => onPlaceTap(place),
            ),
          ),
        ),
      ],
    );
  }
}
