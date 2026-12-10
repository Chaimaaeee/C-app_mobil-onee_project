import 'package:flutter/material.dart';

import '../../models/manager/manager_request_status.dart';
import 'manager_status_badge.dart';

// Widget : en-tête d'une carte de demande
// (initiales, nom de l'agent, matricule, statut).
class RequestHeader extends StatelessWidget {
  final String nom;
  final String initials; // calculées par le modèle
  final String matricule;
  final ManagerRequestStatus status;

  const RequestHeader({
    super.key,
    required this.nom,
    required this.initials,
    required this.matricule,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: c.primaryContainer,
          child: Text(
            initials,
            style: TextStyle(
              color: c.onPrimaryContainer,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nom,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: c.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Mat. $matricule',
                style: TextStyle(fontSize: 12, color: c.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        DecisionBadge(status: status),
      ],
    );
  }
}