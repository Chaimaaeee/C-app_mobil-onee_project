import 'package:flutter/material.dart';

// Une information : un petit titre et sa valeur.
class InfoItem {
  final String label;
  final String value;

  const InfoItem(this.label, this.value);
}

// Widget : les informations sur deux colonnes.
// Avec withBackground = true, elles sont dans un bloc au fond légèrement différent.
// Pas de LayoutBuilder : les lignes utilisent Row + Expanded, ce qui reste
// compatible avec AlertDialog (calcul des dimensions intrinsèques).
class InfoGrid extends StatelessWidget {
  final List<InfoItem> items;
  final bool withBackground;

  const InfoGrid({super.key, required this.items, this.withBackground = true});

  Widget _cellule(InfoItem item, ColorScheme c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.label.toUpperCase(),
          style: TextStyle(
            fontSize: 10.5,
            letterSpacing: 0.3,
            color: c.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          item.value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: c.onSurface,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;

    const espace = 12.0;
    const espaceLignes = 10.0;

    // Les éléments sont regroupés deux par deux : une ligne = deux colonnes.
    final lignes = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      if (i > 0) lignes.add(const SizedBox(height: espaceLignes));
      final gauche = items[i];
      final droite = i + 1 < items.length ? items[i + 1] : null;

      lignes.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _cellule(gauche, c)),
            const SizedBox(width: espace),
            Expanded(
              child: droite == null
                  ? const SizedBox.shrink()
                  : _cellule(droite, c),
            ),
          ],
        ),
      );
    }

    final grille = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lignes,
    );

    if (!withBackground) return grille;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: grille,
    );
  }
}