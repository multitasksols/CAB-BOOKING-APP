import 'package:flutter/material.dart';

class OnlineStatusCard extends StatelessWidget {
  final bool isOnline;
  final ValueChanged<bool> onChanged;

  const OnlineStatusCard({
    super.key,
    required this.isOnline,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = isOnline
        ? Colors.green
        : const Color(0xFFFD8A37);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primaryColor.withOpacity(.25)),
      ),
      child: Row(
        children: [
          /// Status Icon
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isOnline ? Icons.radio_button_checked : Icons.power_settings_new,
              color: primaryColor,
              size: 30,
            ),
          ),

          const SizedBox(width: 16),

          /// Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOnline ? "You're Online" : "You're Offline",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  isOnline
                      ? "You can now receive ride requests."
                      : "Go online to start receiving rides.",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),

          /// Switch
          Switch.adaptive(
            value: isOnline,
            activeColor: const Color(0xFFFD8A37),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
