import 'package:flutter/material.dart';

// Widget : boutons de filtre (ex : Toutes, En attente, Affectées).
// Générique : il marche avec n'importe quel enum.
class SmcFilterBar<T> extends StatelessWidget {
  final List<T> values;
  final String Function(T) labelOf;
  final T selected;
  final ValueChanged<T> onSelected;

  const SmcFilterBar({
    super.key,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final v in values) ...[
            GestureDetector(
              onTap: () => onSelected(v),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: selected == v ? c.primaryContainer : c.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected == v ? c.primary : c.outline,
                    width: selected == v ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  labelOf(v),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected == v ? FontWeight.w700 : FontWeight.w500,
                    color: selected == v ? c.onPrimaryContainer : c.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}