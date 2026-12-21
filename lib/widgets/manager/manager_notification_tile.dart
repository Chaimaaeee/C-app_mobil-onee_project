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
  final VoidCallback? onTap;

  const ManagerNotificationTile({
    super.key,
    required this.notification,
    required this.isNew,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final n = notification;

    return InkWell(
      onTap: onTap,
      child: Container(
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
                      switch (n.type) {
                        ManagerNotificationType.nouvelleDemande => 'Nouvelle demande',
                        ManagerNotificationType.validation => 'Validation enregistrée',
                        ManagerNotificationType.refus => 'Refus enregistré',
                      },
                      style: TextStyle(fontWeight: FontWeight.w700, color: c.primary),
                    ),
                    if (n.demandeLabel != null) Text('Type : ${n.demandeLabel}'),
                    if (n.agentName != null) Text('Demandeur : ${n.agentName}'),
                    Text(
                      n.message,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.4,
                        fontWeight: isNew ? FontWeight.w700 : FontWeight.w500,
                        color: c.onSurface,
                      ),
                    ),
                    if (n.demandeId != null) ...[
                      const SizedBox(height: 4),
                      Text('Demande #${n.demandeId} · ${n.suivi ?? "Suivi"}', style: TextStyle(color: c.primary, fontSize: 12)),
                    ],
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
      ),
    );
  }
}
