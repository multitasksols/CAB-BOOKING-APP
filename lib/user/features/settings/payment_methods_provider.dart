import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only model. There's no backend payment endpoint anywhere in the
/// codebase yet, so this stores card display info on-device — no real
/// payment processing/PCI handling is happening here.
class PaymentMethod {
  final String id;
  final String cardHolderName;
  final String last4;
  final String brand;

  const PaymentMethod({
    required this.id,
    required this.cardHolderName,
    required this.last4,
    required this.brand,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'cardHolderName': cardHolderName,
    'last4': last4,
    'brand': brand,
  };

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
    id: json['id'],
    cardHolderName: json['cardHolderName'],
    last4: json['last4'],
    brand: json['brand'],
  );
}

class PaymentMethodsNotifier extends Notifier<List<PaymentMethod>> {
  static const _key = 'payment_methods';

  @override
  List<PaymentMethod> build() {
    _restore();
    return [];
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_key) ?? [];
      state = list.map((e) => PaymentMethod.fromJson(jsonDecode(e))).toList();
    } catch (e) {
      debugPrint("❌ Error restoring payment methods: $e");
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      state.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<void> addCard({
    required String cardHolderName,
    required String cardNumber,
    required String brand,
  }) async {
    final digitsOnly = cardNumber.replaceAll(RegExp(r'\D'), '');
    final last4 = digitsOnly.length >= 4
        ? digitsOnly.substring(digitsOnly.length - 4)
        : digitsOnly;

    final method = PaymentMethod(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      cardHolderName: cardHolderName,
      last4: last4,
      brand: brand,
    );

    state = [...state, method];
    await _persist();
  }

  Future<void> removeCard(String id) async {
    state = state.where((c) => c.id != id).toList();
    await _persist();
  }
}

final paymentMethodsProvider =
    NotifierProvider<PaymentMethodsNotifier, List<PaymentMethod>>(
      PaymentMethodsNotifier.new,
    );
