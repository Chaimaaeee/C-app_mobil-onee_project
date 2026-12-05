import 'package:flutter/material.dart';

import '../../models/request_item.dart';

// Widget : la petite étiquette colorée du statut (En attente, Validée, Refusée).
class StatusBadge extends StatelessWidget {
  final RequestStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final String label;
    final Color background;
    final Color textColor;

    switch (status) {
      case RequestStatus.validee:
        label = 'Validée';
        background = isDark ? const Color(0xFF04342C) : const Color(0xFFE1F5EE);
        textColor = isDark ? const Color(0xFF9FE1CB) : const Color(0xFF0F6E56);
      case RequestStatus.refusee:
        label = 'Refusée';
        background = isDark ? const Color(0xFF501313) : const Color(0xFFFCEBEB);
        textColor = isDark ? const Color(0xFFF7C1C1) : const Color(0xFF791F1F);
      case RequestStatus.enAttente:
        label = 'En attente';
        background = isDark ? const Color(0xFF412402) : const Color(0xFFFAEEDA);
        textColor = isDark ? const Color(0xFFFAC775) : const Color(0xFF633806);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w500, color: textColor)),
    );
  }
}