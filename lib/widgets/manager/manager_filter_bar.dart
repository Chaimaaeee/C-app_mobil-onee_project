import 'package:flutter/material.dart';

import '../../models/manager/manager_request_status.dart';

// Widget : les boutons de filtre (Toutes, En attente, Validées, Refusées).
class DecisionFilterBar extends StatelessWidget {
  final ManagerRequestFilter selected;
  final ValueChanged<ManagerRequestFilter> onSelected;

  const DecisionFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    // Défile horizontalement si l'écran est étroit.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final f in ManagerRequestFilter.values) ...[
            GestureDetector(
              onTap: () => onSelected(f),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected == f ? c.primaryContainer : c.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected == f ? c.primary : c.outline,
                    width: selected == f ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  f.label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight:
                        selected == f ? FontWeight.w700 : FontWeight.w500,
                    color:
                        selected == f ? c.onPrimaryContainer : c.onSurfaceVariant,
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