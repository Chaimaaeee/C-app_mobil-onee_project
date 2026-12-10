import 'package:flutter/material.dart';

import '../../models/admin_page.dart';

// Barre de navigation du bas de l'admin : une icône + un nom par page.
// Même style que la barre de l'espace agent.
class AdminBottomNav extends StatelessWidget {
  // Index de la page active.
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const AdminBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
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
          children: List.generate(adminPages.length, (i) {
            final page = adminPages[i];
            final selected = i == selectedIndex;
            final color = selected ? colors.primary : colors.onSurfaceVariant;

            return Expanded(
              child: InkWell(
                onTap: () => onSelected(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(page.icon, color: color, size: 24),
                      const SizedBox(height: 2),
                      Text(
                        page.title,
                        style: TextStyle(fontSize: 11, color: color),
                      ),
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