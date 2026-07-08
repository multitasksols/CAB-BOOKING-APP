import 'package:flutter/material.dart';

class SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const SettingTile({
    super.key,

    required this.icon,

    required this.title,

    this.subtitle,

    this.trailing,

    this.onTap,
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

        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),

        leading: Container(
          padding: const EdgeInsets.all(10),

          decoration: BoxDecoration(
            color: const Color(0xFFFD8A37).withOpacity(0.12),

            shape: BoxShape.circle,
          ),

          child: Icon(icon, color: const Color(0xFFFD8A37), size: 22),
        ),

        title: Text(
          title,

          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),

        subtitle: subtitle != null
            ? Text(subtitle!, style: const TextStyle(color: Colors.grey))
            : null,

        trailing: trailing,
      ),
    );
  }
}
