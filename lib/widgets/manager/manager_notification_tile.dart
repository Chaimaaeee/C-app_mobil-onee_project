import 'package:flutter/material.dart';

import '../../models/manager/manager_notification.dart';
import '../../utils/manager_format.dart';
import 'notification_colors.dart';

// Widget : une ligne de notification, comme sur la version web.
// Un trait de couleur à gauche : bleu foncé pour une nouvelle demande à traiter,
// bleu clair pour une validation ou un refus.
// Le message est en gras et la date en petit dessous.
// Une notification "nouvelle" (jamais vue avant l'ouverture de la page)
// a un fond teinté de bleu, pour la distinguer des autres.
class ManagerNotificationTile extends StatelessWidget {
  final ManagerNotification notification;
  final bool isNew;

  const ManagerNotificationTile({
    super.key,
    required this.notification,
    required this.isNew,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final n = notification;

    return Container(
      color: isNew ? c.primaryContainer.withAlpha(90) : c.surface,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: notificationBarColor(context, n.type)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.message,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.4,
                        fontWeight: isNew ? FontWeight.w700 : FontWeight.w500,
                        color: c.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fmtDateTime(n.date),
                      style: TextStyle(fontSize: 11.5, color: c.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
