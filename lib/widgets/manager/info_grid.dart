import 'package:flutter/material.dart';

// Une information : un petit titre et sa valeur.
class InfoItem {
  final String label;
  final String value;

  const InfoItem(this.label, this.value);
}

// Widget : les informations sur deux colonnes.
// Avec withBackground = true, elles sont dans un bloc au fond légèrement différent.
class InfoGrid extends StatelessWidget {
  final List<InfoItem> items;
  final bool withBackground;

  const InfoGrid({super.key, required this.items, this.withBackground = true});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;

    final grille = LayoutBuilder(
      builder: (context, constraints) {
        const espace = 12.0;
        final largeur = (constraints.maxWidth - espace) / 2;

        return Wrap(
          spacing: espace,
          runSpacing: 10,
          children: [
            for (final item in items)
              SizedBox(
                width: largeur,
                child: Column(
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
                ),
              ),
          ],
        );
      },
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