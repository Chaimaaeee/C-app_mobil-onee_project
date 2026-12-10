import 'package:flutter/material.dart';

import '../../models/division.dart';

// Widget : la carte d'une division.
//  - l'en-tête : nom, nombre de services, modifier, supprimer, flèche
//  - quand elle est ouverte : la liste de ses services (modifier / supprimer)
class DivisionCard extends StatelessWidget {
  final Division division;
  final bool expanded; // true = ouverte
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onEditService;
  final ValueChanged<String> onDeleteService;

  const DivisionCard({
    super.key,
    required this.division,
    required this.expanded,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onEditService,
    required this.onDeleteService,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final count = division.services.length;
    final subtitle = count == 0
        ? 'Aucun service'
        : '$count service${count > 1 ? 's' : ''}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias, // garde l'effet de clic dans les coins
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        children: [
          // ---------- En-tête ----------
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          division.nom,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _ActionIcon(
                    icon: Icons.edit_outlined,
                    tooltip: 'Modifier la division',
                    color: colors.onSurfaceVariant,
                    onTap: onEdit,
                  ),
                  _ActionIcon(
                    icon: Icons.delete_outline,
                    tooltip: 'Supprimer la division',
                    color: colors.error,
                    onTap: onDelete,
                  ),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),

          // ---------- Les services (quand la carte est ouverte) ----------
          if (expanded && count == 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.outline)),
              ),
              child: Text(
                'Aucun service dans cette division.',
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
            ),
          if (expanded)
            for (final service in division.services)
              _ServiceRow(
                nom: service,
                onEdit: () => onEditService(service),
                onDelete: () => onDeleteService(service),
              ),
        ],
      ),
    );
  }
}

// Une ligne de service (privée : utilisée seulement dans ce fichier).
class _ServiceRow extends StatelessWidget {
  final String nom;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ServiceRow({
    required this.nom,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 2, 8, 2),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              nom,
              style: TextStyle(fontSize: 13, color: colors.onSurface),
            ),
          ),
          _ActionIcon(
            icon: Icons.edit_outlined,
            tooltip: 'Modifier le service',
            color: colors.onSurfaceVariant,
            onTap: onEdit,
          ),
          _ActionIcon(
            icon: Icons.delete_outline,
            tooltip: 'Supprimer le service',
            color: colors.error,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}

// Un petit bouton-icône (crayon ou poubelle).
class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const _ActionIcon({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 20,
      icon: Icon(icon, color: color),
      onPressed: onTap,
    );
  }
}