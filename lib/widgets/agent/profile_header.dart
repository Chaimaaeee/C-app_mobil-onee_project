import 'package:flutter/material.dart';

import '../../models/agent.dart';

// Widget : l'en-tête du profil (avatar avec initiales, nom, grade et service).
class ProfileHeader extends StatelessWidget {
  final Agent agent;

  const ProfileHeader({super.key, required this.agent});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Text(
            agent.initiales,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w500,
              color: colors.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(agent.nom,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: colors.onSurface)),
        Text('${agent.role} · ${agent.service}',
            style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant)),
      ],
    );
  }
}