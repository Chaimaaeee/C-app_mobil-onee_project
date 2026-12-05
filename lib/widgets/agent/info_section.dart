import 'package:flutter/material.dart';

// Widget : une carte avec un titre et des lignes "libellé ... valeur".
// Si on donne "onEdit", un bouton "Modifier" apparaît à droite du titre.
class InfoSection extends StatelessWidget {
  final String title;
  final Map<String, String> lines; // libellé -> valeur
  final VoidCallback? onEdit;

  const InfoSection({
    super.key,
    required this.title,
    required this.lines,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final entries = lines.entries.toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre + bouton Modifier (facultatif).
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(title,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: colors.onSurface)),
                ),
              ),
              if (onEdit != null)
                TextButton(onPressed: onEdit, child: const Text('Modifier')),
            ],
          ),
          // Les lignes, séparées par un trait fin.
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colors.outline),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entries[i].key,
                      style: TextStyle(
                          fontSize: 13, color: colors.onSurfaceVariant)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(entries[i].value,
                        textAlign: TextAlign.end,
                        style:
                            TextStyle(fontSize: 13, color: colors.onSurface)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}