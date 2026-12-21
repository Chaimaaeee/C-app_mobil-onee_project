import 'package:flutter/material.dart';
import '../../models/manager/manager_notification.dart';

import '../../services/manager_service.dart';
import '../../widgets/manager/manager_notification_tile.dart';

// Page "Notifications" : une seule liste, comme sur la version web,
// avec un trait fin entre les lignes.
// Les notifications sont marquées comme vues dès l'ouverture de l'onglet
// (voir ManagerService.openNotifications). Celles qui étaient nouvelles
// ont une couleur de fond différente tant que tu restes sur la page.
class ManagerNotificationsScreen extends StatelessWidget {
  final ValueChanged<ManagerNotification>? onOpenRequest;
  const ManagerNotificationsScreen({super.key, this.onOpenRequest});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: ManagerService.instance,
      builder: (context, _) {
        final service = ManagerService.instance;
        final liste = service.notifications;
        final nouvelles = service.nouvelles;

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
            // Un seul bloc arrondi qui contient toutes les lignes.
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.outline),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < liste.length; i++) ...[
                    if (i > 0) Divider(height: 1, thickness: 1, color: c.outline),
                    ManagerNotificationTile(
                      notification: liste[i],
                      isNew: nouvelles.contains(liste[i].id) || !liste[i].isRead,
                      onTap: liste[i].demandeType == null ? null : () => onOpenRequest?.call(liste[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}