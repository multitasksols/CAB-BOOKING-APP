import 'package:flutter/material.dart';

class SelectOnMapCard extends StatelessWidget {
  final VoidCallback onTap;

  const SelectOnMapCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.deepPurple.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.map, color: Colors.deepPurple, size: 22),
      ),
      title: const Text(
        "Select Destination on Map",
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: Colors.black87,
        ),
      ),
      subtitle: Text(
        "Set your pin manually",
        style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.black26),
    );
  }
}
