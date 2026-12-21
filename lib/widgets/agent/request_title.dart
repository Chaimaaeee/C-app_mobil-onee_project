import 'package:flutter/material.dart';
import '../../models/request_item.dart';
import '../../utils/format_utils.dart';
import '../agent/app_card.dart';
import '../../widgets/agent/status_badge.dart';

// Widget : une ligne de la liste des demandes (titre, dates, statut).
// Si on donne "onTap", la ligne devient cliquable (ouvre le détail).
class RequestTile extends StatelessWidget {
  final RequestItem item;
  final VoidCallback? onTap;

  const RequestTile({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: colors.onSurface)),
                Text(
                    '${formatDate(item.dateDebut)} → ${formatDate(item.dateFin)} · ${item.jours} j',
                    style: TextStyle(
                        fontSize: 12, color: colors.onSurfaceVariant)),
                if (item.affectation != null)
                  Text(item.affectation!, style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
              ],
            ),
          ),
          StatusBadge(status: item.status),
          // Petite icône PDF quand le document est disponible.
          if (item.hasPdf) ...[
            const SizedBox(width: 8),
            Icon(Icons.picture_as_pdf_outlined,
                size: 18, color: colors.onSurfaceVariant),
          ],
          if (onTap != null)
            Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
        ],
      ),
    );
  }
}