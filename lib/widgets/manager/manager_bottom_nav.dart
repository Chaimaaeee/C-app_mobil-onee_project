import 'package:flutter/material.dart';

import '../../models/manager/manager_page.dart';

// Barre du bas du responsable : Congés, Missions, Notifications.
// Sur chaque onglet, une pastille rouge : un nombre (demandes en attente)
// ou un simple point (notifications non lues).
class ManagerBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  // Une valeur par onglet : 0 = pas de pastille.
  final List<int> counts;

  const ManagerBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.counts,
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
          children: List.generate(managerPages.length, (i) {
            final page = managerPages[i];
            final selected = i == currentIndex;
            final color = selected ? colors.primary : colors.onSurfaceVariant;
            final count = i < counts.length ? counts[i] : 0;

            return Expanded(
              child: InkWell(
                onTap: () => onTap(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Badge(
                        isLabelVisible: count > 0,
                        label: page.dotBadge ? null : Text('$count'),
                        smallSize: 9,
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