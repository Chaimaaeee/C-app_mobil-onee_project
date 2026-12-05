import 'package:flutter/material.dart';

import '../../models/app_page.dart';

// Barre de navigation du bas : une icône + un nom par page.
class AppBottomNav extends StatelessWidget {
  // Index de la page active. -1 = aucune (ex : page Notifications).
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outline)),
      ),
      // SafeArea évite que la barre passe sous les boutons du téléphone.
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(bottomPages.length, (i) {
            final page = bottomPages[i];
            final selected = i == currentIndex;
            final color = selected ? colors.primary : colors.onSurfaceVariant;

            return Expanded(
              child: InkWell(
                onTap: () => onTap(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(page.icone, color: color, size: 24),
                      const SizedBox(height: 2),
                      Text(page.title, style: TextStyle(fontSize: 11, color: color)),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}