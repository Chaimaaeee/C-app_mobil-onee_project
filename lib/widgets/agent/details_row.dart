import 'package:flutter/material.dart';

// Widget : une ligne "libellé ........ valeur" dans l'écran de détail.
class DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const DetailRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant)),
          const SizedBox(width: 16),
          // Expanded + textAlign.end : les longues valeurs passent à la ligne.
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                style: TextStyle(fontSize: 13, color: colors.onSurface)),
          ),
        ],
      ),
    );
  }
}
