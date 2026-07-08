import 'package:flutter/material.dart';
import '../../location/recent_places/recent_place.dart';
import '../../location/recent_places/recent_places_service.dart';

class RecentDestinationsList extends StatelessWidget {
  final ValueChanged<RecentPlace> onPlaceTap;

  const RecentDestinationsList({super.key, required this.onPlaceTap});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RecentPlace>>(
      future: RecentPlacesService().getPlaces(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final recentPlaces = snapshot.data!;

        if (recentPlaces.isEmpty) {
          return Card(
            elevation: 0,
            color: Colors.grey.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: const ListTile(
              leading: Icon(Icons.history),
              title: Text("No recent destinations"),
              subtitle: Text("Your recent trips will appear here"),
            ),
          );
        }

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
            ...recentPlaces.map(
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
      },
    );
  }
}
