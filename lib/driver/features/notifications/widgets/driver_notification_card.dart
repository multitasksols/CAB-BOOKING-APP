import 'package:flutter/material.dart';
import '../models/driver_notification_model.dart';

class DriverNotificationCard extends StatelessWidget {
  final DriverNotificationModel notification;
  final VoidCallback? onTap;

  const DriverNotificationCard({
    super.key,
    required this.notification,
    this.onTap,
  });

  IconData _getIcon() {
    switch (notification.type) {
      case DriverNotificationType.rideRequest:
        return Icons.local_taxi_rounded;
      case DriverNotificationType.tripUpdate:
        return Icons.navigation_rounded;
      case DriverNotificationType.earnings:
        return Icons.account_balance_wallet_rounded;
      case DriverNotificationType.rating:
        return Icons.star_rounded;
      case DriverNotificationType.system:
        return Icons.notifications_active_rounded;
    }
  }

  Color _getIconColor() {
    switch (notification.type) {
      case DriverNotificationType.rideRequest:
        return const Color(0xFFFD8A37);
      case DriverNotificationType.tripUpdate:
        return Colors.blue.shade600;
      case DriverNotificationType.earnings:
        return Colors.green.shade600;
      case DriverNotificationType.rating:
        return Colors.amber.shade700;
      case DriverNotificationType.system:
        return Colors.purple.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = _getIconColor();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: notification.isRead ? Colors.white : iconColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: notification.isRead ? Colors.grey.shade200 : iconColor.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Type Icon
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_getIcon(), color: iconColor, size: 24),
                ),
                const SizedBox(width: 14),

                /// Notification Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: notification.isRead ? FontWeight.w600 : FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          Text(
                            notification.date,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.message,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),

                if (!notification.isRead) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFD8A37),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
