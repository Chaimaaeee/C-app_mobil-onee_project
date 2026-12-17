import 'package:flutter/material.dart';
import '../../models/agent.dart';
import '../agent/app_card.dart';
// Widget : le petit bloc "Agent" affiché en haut des formulaires.
// Ces informations ne se modifient pas (elles viennent de l'administration).
class AgentInfoCard extends StatelessWidget {
  final Agent agent;

  const AgentInfoCard({super.key, required this.agent});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final small = TextStyle(fontSize: 12, color: colors.onSurfaceVariant);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Agent', style: small),
          Text('${agent.nom} · ${agent.service}',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: colors.onSurface)),
          Text('${agent.division} · ${agent.situation}', style: small),
        ],
      ),
    );
  }
}