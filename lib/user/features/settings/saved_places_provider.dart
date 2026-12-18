import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedPlace {
  final String id;
  final String label; // "Home", "Work", or a custom name
  final String address;
  final double? latitude;
  final double? longitude;

  const SavedPlace({
    required this.id,
    required this.label,
    required this.address,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'address': address,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };

  factory SavedPlace.fromJson(Map<String, dynamic> json) => SavedPlace(
        id: json['id'],
        label: json['label'],
        address: json['address'],
        latitude: json['latitude'] != null
            ? double.tryParse(json['latitude'].toString())
            : null,
        longitude: json['longitude'] != null
            ? double.tryParse(json['longitude'].toString())
            : null,
      );
}

class SavedPlacesNotifier extends Notifier<List<SavedPlace>> {
  static const _key = 'saved_places';

  @override
  List<SavedPlace> build() {
    _restore();
    return [];
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_key) ?? [];
      state = list.map((e) => SavedPlace.fromJson(jsonDecode(e))).toList();
    } catch (e) {
      debugPrint("❌ Error restoring saved places: $e");
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      state.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<void> addPlace({
    required String label,
    required String address,
    double? latitude,
    double? longitude,
  }) async {
    final place = SavedPlace(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      label: label,
      address: address,
      latitude: latitude,
      longitude: longitude,
    );
    state = [...state, place];
    await _persist();
  }

  Future<void> removePlace(String id) async {
    state = state.where((p) => p.id != id).toList();
    await _persist();
  }
}

final savedPlacesProvider =
    NotifierProvider<SavedPlacesNotifier, List<SavedPlace>>(
      SavedPlacesNotifier.new,
    );
