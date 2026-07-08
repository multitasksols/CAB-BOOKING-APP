import 'package:flutter/material.dart';

class DashboardHeader extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onNotificationTap;

  const DashboardHeader({
    super.key,
    required this.onMenuTap,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // /// MENU BUTTON
        // Material(
        //   color: Colors.white,
        //   elevation: 3,
        //   borderRadius: BorderRadius.circular(16),
        //   child: InkWell(
        //     onTap: onMenuTap,
        //     borderRadius: BorderRadius.circular(16),
        //     child: const SizedBox(
        //       width: 50,
        //       height: 50,
        //       child: Icon(Icons.menu_rounded, color: Color(0xFFFD8A37)),
        //     ),
        //   ),
        // ),
        const SizedBox(width: 14),

        /// TITLE
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                "Good Morning 👋",
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              SizedBox(height: 3),
              Text(
                "Driver Dashboard",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        /// NOTIFICATION
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.white,
              elevation: 3,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onNotificationTap,
                child: const SizedBox(
                  width: 50,
                  height: 50,
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: Color(0xFFFD8A37),
                  ),
                ),
              ),
            ),

            Positioned(
              right: 6,
              top: 6,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.red,
                  border: Border.all(color: Colors.white, width: 2),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
