import 'package:flutter/material.dart';

// Widget : une ligne de service, à l'intérieur d'une carte de division.
class ServiceRow extends StatelessWidget {
  final String name;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ServiceRow({
    super.key,
    required this.name,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 2, 2, 2),
      decoration: BoxDecoration(
        // Fond légèrement différent du reste de la carte (couleur du thème).
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: c.outline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                name,
                style: TextStyle(fontSize: 14, color: c.onSurface),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Modifier',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.edit_outlined, color: c.onSurfaceVariant, size: 20),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Supprimer',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.delete_outline, color: c.error, size: 20),
            onPressed: onDelete,
          ),
          const SizedBox(width: 38), // aligne avec la colonne des flèches
        ],
      ),
    );
  }
}