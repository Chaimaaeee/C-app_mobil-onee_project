import 'package:flutter/material.dart';

import '../../models/app_notification.dart';
import '../../utils/format_utils.dart';

// Widget : une notification dans la liste.
// Non lue : titre en gras + petit point. On la touche pour la marquer comme lue.
class NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Icône et couleurs selon le type de notification.
    final IconData icon;
    final Color background;
    final Color foreground;

    switch (notification.type) {
      case NotificationType.validee:
        icon = Icons.check_circle_outline;
        background = isDark ? const Color(0xFF04342C) : const Color(0xFFE1F5EE);
        foreground = isDark ? const Color(0xFF9FE1CB) : const Color(0xFF0F6E56);
      case NotificationType.refusee:
        icon = Icons.cancel_outlined;
        background = isDark ? const Color(0xFF501313) : const Color(0xFFFCEBEB);
        foreground = isDark ? const Color(0xFFF7C1C1) : const Color(0xFF791F1F);
      case NotificationType.recue:
        icon = Icons.hourglass_empty_outlined;
        background = isDark ? const Color(0xFF412402) : const Color(0xFFFAEEDA);
        foreground = isDark ? const Color(0xFFFAC775) : const Color(0xFF633806);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outline),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: foreground),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: notification.read
                              ? FontWeight.w400
                              : FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (notification.demandeType != null)
                        Text('Type : ${notification.demandeType}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.primary)),
                      Text(notification.message,
                          style: TextStyle(
                              fontSize: 13, color: colors.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text(formatDate(notification.date),
                          style: TextStyle(
                              fontSize: 11, color: colors.onSurfaceVariant)),
                    ],
                  ),
                ),
                // Petit point : notification non lue.
                if (!notification.read)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6, left: 8),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}