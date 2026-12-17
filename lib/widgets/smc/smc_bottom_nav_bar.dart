import 'package:flutter/material.dart';

import '../../models/smc/smc_page.dart';

// Barre du bas du SMC : Parc automobile, Demandes mission, Affectations.
// Une pastille rouge avec un nombre sur les pages qui le demandent (showCount).
class SmcBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int pendingCount; // missions en attente d'affectation

  const SmcBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.pendingCount,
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
          children: List.generate(smcPages.length, (i) {
            final page = smcPages[i];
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
                      Badge(
                        isLabelVisible: page.showCount && pendingCount > 0,
                        label: Text('$pendingCount'),
                        backgroundColor: colors.error,
                        textColor: colors.onError,
                        child: Icon(page.icon, color: color, size: 24),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        page.label,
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