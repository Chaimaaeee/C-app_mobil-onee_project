import 'package:flutter/material.dart';

import 'tone_colors.dart';

// Widget : petit badge arrondi (Disponible, En mission, En attente, Affectée…).
class StatusPill extends StatelessWidget {
  final String label;
  final SmcTone tone;
  final IconData? icon;

  const StatusPill({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final style = toneStyle(context, tone);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: style.fond,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: style.texte),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: style.texte,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}