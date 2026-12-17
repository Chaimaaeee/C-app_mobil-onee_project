import 'package:flutter/material.dart';

import '../../models/app_notification.dart';
import '../../services/notification_service.dart';
import '../../widgets/agent/notification_tile.dart';

// Page "Notifications" : la liste des alertes de l'agent.
// On touche une notification pour la marquer comme lue.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  Future<void> _read(BuildContext context, [int? id]) async {
    try {
      await NotificationService.markAsRead(id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ValueListenableBuilder<List<AppNotification>>(
      valueListenable: NotificationService.notifications,
      builder: (context, list, _) {
        if (list.isEmpty) {
          return Center(
            child: Text(
              'Aucune notification',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          );
        }

        final unread = list.where((n) => !n.read).length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Résumé + bouton "Tout marquer comme lu".
            Row(
              children: [
                Expanded(
                  child: Text(
                    unread == 0 ? 'Tout est lu' : '$unread non lue(s)',
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                if (unread > 0)
                  TextButton(
                    onPressed: () => _read(context),
                    child: const Text('Tout marquer comme lu'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (final n in list)
              NotificationTile(
                notification: n,
                onTap: () => _read(context, n.id),
              ),
          ],
        );
      },
    );
  }
}
