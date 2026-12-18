import 'package:flutter/material.dart';

class SupportTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const SupportTile({
    super.key,

    required this.icon,

    required this.title,

    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),
      ),

      child: ListTile(
        onTap: onTap,

        leading: CircleAvatar(
          backgroundColor: const Color(0xFFFD8A37).withValues(alpha: .15),

          child: Icon(icon, color: const Color(0xFFFD8A37)),
        ),

        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),

        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
