import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmergencyContact {
  final String id;
  final String name;
  final String phone;

  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
  });

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(
        id: json['id'],
        name: json['name'],
        phone: json['phone'],
      );
}

class EmergencyContactsNotifier extends Notifier<List<EmergencyContact>> {
  static const _key = 'emergency_contacts';

  @override
  List<EmergencyContact> build() {
    _restore();
    return [];
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_key) ?? [];
      state = list
          .map((e) => EmergencyContact.fromJson(jsonDecode(e)))
          .toList();
    } catch (e) {
      debugPrint("❌ Error restoring emergency contacts: $e");
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      state.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<void> addContact({required String name, required String phone}) async {
    final contact = EmergencyContact(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      phone: phone,
    );
    state = [...state, contact];
    await _persist();
  }

  Future<void> removeContact(String id) async {
    state = state.where((c) => c.id != id).toList();
    await _persist();
  }
}

final emergencyContactsProvider =
    NotifierProvider<EmergencyContactsNotifier, List<EmergencyContact>>(
      EmergencyContactsNotifier.new,
    );
