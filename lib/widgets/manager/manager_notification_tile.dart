import 'package:flutter/material.dart';

import '../../models/manager/manager_request_status.dart';
import '../../models/manager/manager_notification.dart';
import '../../utils/manager_format.dart';
import 'status_color.dart';

// Widget : une notification (icône, texte, date).
// Non lue : un trait bleu à gauche. Toucher la carte la marque comme lue.
class ManagerNotificationTile extends StatelessWidget {
  final ManagerNotification notification;
  final VoidCallback onTap;

  const ManagerNotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final n = notification;

    // Icône et couleurs selon la sorte de notification.
    late final IconData icone;
    late final Color fond;
    late final Color couleur;
    switch (n.type) {
      case ManagerNotificationType.nouvelleDemande:
        icone = Icons.add_circle_outline;
        fond = c.primaryContainer;
        couleur = c.onPrimaryContainer;
        break;
      case ManagerNotificationType.validation:
        final s = statusStyle(context, ManagerRequestStatus.validee);
        icone = Icons.check_circle_outline;
        fond = s.fond;
        couleur = s.texte;
        break;
      case ManagerNotificationType.refus:
        final s = statusStyle(context, ManagerRequestStatus.refusee);
        icone = Icons.cancel_outlined;
        fond = s.fond;
        couleur = s.texte;
        break;
    }

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.outline),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Trait de gauche : visible seulement si non lue.
                Container(
                  width: 4,
                  color: n.isRead ? Colors.transparent : c.primary,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: fond,
                          child: Icon(icone, color: couleur, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.message,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.4,
                                  fontWeight:
                                      n.isRead ? FontWeight.w400 : FontWeight.w600,
                                  color: c.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                fmtDateTime(n.date),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: c.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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