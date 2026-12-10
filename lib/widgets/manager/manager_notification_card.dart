
import 'package:flutter/material.dart';

import '../../models/manager/manager_notification.dart';

class ManagerNotificationCard extends StatelessWidget {
  final ManagerNotification notification;
  final VoidCallback onTap;

  const ManagerNotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    late Color color;
    late IconData icon;

    switch (notification.type) {
      case ManagerNotificationType.nouvelleDemande:
        color = Colors.blue;
        icon = Icons.add_circle_outline;
        break;
      case ManagerNotificationType.validation:
        color = Colors.green;
        icon = Icons.check_circle_outline;
        break;
      case ManagerNotificationType.refus:
        color = Colors.red;
        icon = Icons.cancel_outlined;
        break;
    }

    final date = notification.date;
    final dateText =
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} - '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: notification.isRead ? Colors.transparent : color,
                width: 3,
              ),
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(icon, color: color, size: 15),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: notification.isRead
                            ? FontWeight.normal
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      dateText,
                      style: const TextStyle(
                          fontSize: 8, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              if (!notification.isRead)
                const Icon(Icons.circle, color: Colors.blue, size: 7),
            ],
          ),
        ),
      ),
    );
  }
}
