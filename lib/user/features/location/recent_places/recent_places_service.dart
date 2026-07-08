import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'recent_place.dart';

class RecentPlacesService {
  static const _key = 'recent_places';

  Future<List<RecentPlace>> getPlaces() async {
    final prefs = await SharedPreferences.getInstance();

    final list = prefs.getStringList(_key) ?? [];

    return list.map((e) => RecentPlace.fromJson(jsonDecode(e))).toList();
  }

  Future<void> addPlace(RecentPlace place) async {
    final prefs = await SharedPreferences.getInstance();

    final places = await getPlaces();

    // Remove duplicate address
    places.removeWhere((e) => e.address == place.address);

    // Add newest at top
    places.insert(0, place);

    // Keep only last 2
    if (places.length > 2) {
      places.removeRange(2, places.length);
    }

    await prefs.setStringList(
      _key,
      places.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }
}
