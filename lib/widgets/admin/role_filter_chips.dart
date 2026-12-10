import 'package:flutter/material.dart';

import '../../models/user_filter.dart';

// Widget : les pastilles de filtre (Tous, Agents, Chefs, Admin),
// de même largeur, sur toute la ligne.
class RoleFilterChips extends StatelessWidget {
  final UserFilter selected;
  final ValueChanged<UserFilter> onSelected;

  const RoleFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final filters = UserFilter.values;

    return Row(
      children: [
        for (var i = 0; i < filters.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          // Expanded : chaque pastille prend la même largeur.
          Expanded(
            child: _FilterPill(
              label: filters[i].label,
              selected: filters[i] == selected,
              onTap: () => onSelected(filters[i]),
            ),
          ),
        ],
      ],
    );
  }
}

// Une pastille (privée : utilisée seulement dans ce fichier).
class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colors.primaryContainer : colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: selected ? colors.primary : colors.outline),
      ),
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 34,
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}