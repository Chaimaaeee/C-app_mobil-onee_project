import 'package:flutter/material.dart';

import '../../models/connected_user.dart';

// Widget : nom et rôle de la personne connectée (centrés).
class UserHeader extends StatelessWidget {
  final ConnectedUser user;

  const UserHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final gris = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      children: [
        Text(
          user.nom,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          user.role,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: gris),
        ),
      ],
    );
  }
}