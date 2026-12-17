import 'package:flutter/material.dart';

// Widget : une case avec un solde de congés (ex : "Solde disponible : 17 j").
class BalanceCard extends StatelessWidget {
  final String label;
  final num days;

  const BalanceCard({super.key, required this.label, required this.days});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            '$days j',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
