import 'package:flutter/material.dart';

import '../../models/request_item.dart';

const List<String> _months = [
  'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
  'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
];

class RequestFilterBar extends StatelessWidget {
  final int month; // 1 à 12
  final int year; // ex : 2026
  final RequestKind kind;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<RequestKind> onKindChanged;

  const RequestFilterBar({
    super.key,
    required this.month,
    required this.year,
    required this.kind,
    required this.onMonthChanged,
    required this.onYearChanged,
    required this.onKindChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        children: [
          // Ligne 1 : le mois et l'année, côte à côte.
          Row(
            children: [
              Expanded(
                child: _ArrowGroup(
                  label: _months[month - 1],
                  // Le mois tourne : après Décembre, on revient à Janvier.
                  onPrev: () => onMonthChanged(month == 1 ? 12 : month - 1),
                  onNext: () => onMonthChanged(month == 12 ? 1 : month + 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ArrowGroup(
                  label: '$year',
                  // Un clic = l'année d'avant / l'année d'après (sans limite).
                  onPrev: () => onYearChanged(year - 1),
                  onNext: () => onYearChanged(year + 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Ligne 2 : Congés ou Missions.
          Row(
            children: [
              Expanded(
                child: _KindButton(
                  label: 'Congés',
                  selected: kind == RequestKind.conge,
                  onTap: () => onKindChanged(RequestKind.conge),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KindButton(
                  label: 'Missions',
                  selected: kind == RequestKind.mission,
                  onTap: () => onKindChanged(RequestKind.mission),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Un groupe "‹ texte ›" (privé : utilisé seulement dans ce fichier).
class _ArrowGroup extends StatelessWidget {
  final String label;
  final VoidCallback? onPrev; // null = flèche désactivée
  final VoidCallback? onNext;

  const _ArrowGroup({required this.label, this.onPrev, this.onNext});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _ArrowButton(icon: Icons.chevron_left, onTap: onPrev),
          const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              // FittedBox : le texte rétrécit s'il est trop long.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          _ArrowButton(icon: Icons.chevron_right, onTap: onNext),
        ],
      ),
    );
  }
}

// Une petite flèche carrée.
class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _ArrowButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final enabled = onTap != null;

    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
        side: BorderSide(color: colors.outline),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(
            icon,
            size: 20,
            color: enabled ? colors.primary : colors.outline,
          ),
        ),
      ),
    );
  }
}

// Un bouton "Congés" ou "Missions".
class _KindButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _KindButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colors.primary : colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? colors.primary : colors.outline),
      ),
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 38,
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}