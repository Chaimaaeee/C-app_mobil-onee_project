import 'package:flutter/material.dart';

import '../../services/manager_service.dart';
import '../../widgets/manager/manager_notification_tile.dart';

// Page "Notifications" : nouvelles demandes et décisions du responsable.
// Toucher une notification la marque comme lue.
class ManagerNotificationsScreen extends StatelessWidget {
  const ManagerNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: ManagerService.instance,
      builder: (context, _) {
        final service = ManagerService.instance;
        final liste = service.notifications;

        if (liste.isEmpty) {
          return Center(
            child: Text(
              'Aucune notification',
              style: TextStyle(color: c.onSurfaceVariant),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Le bouton n'apparaît que s'il reste des notifications non lues.
            if (service.unreadCount > 0)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: service.markAllRead,
                  child: const Text('Tout marquer comme lu'),
                ),
              ),
            for (final n in liste) ...[
              ManagerNotificationTile(
                notification: n,
                onTap: () => service.markRead(n.id),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}