import 'package:flutter/material.dart';

import '../../models/request_item.dart';
import '../../services/agent_service.dart';
import '../../services/request_service.dart';
import '../../widgets/agent/balance_card.dart';
import '../../widgets/agent/choice_card.dart';
import '../../widgets/agent/request_title.dart';
import 'leave_form_screen.dart';
import 'mission_form_screen.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final agent = AgentService.agent;
    final titleStyle = TextStyle(
        fontSize: 14, fontWeight: FontWeight.w500, color: colors.onSurface);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bonjour, ${agent.nom}',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: colors.onSurface)),
          const SizedBox(height: 12),

        
          Row(
            children: [
              Expanded(
                  child: BalanceCard(
                      label: 'Solde disponible', days: agent.soldeDisponible)),
              const SizedBox(width: 10),
              Expanded(
                  child: BalanceCard(
                      label: 'Solde annuel', days: agent.soldeAnnuel)),
            ],
          ),
          const SizedBox(height: 16),

        
          Text('Accès rapide', style: titleStyle),
          const SizedBox(height: 8),
          ChoiceCard(
            icon: Icons.calendar_today_outlined,
            title: 'Demander un congé',
            subtitle: 'Remplir le formulaire',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LeaveFormScreen()),
            ),
          ),
          ChoiceCard(
            icon: Icons.place_outlined,
            title: 'Demander une mission',
            subtitle: 'Ordre de mission',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MissionFormScreen()),
            ),
          ),
          const SizedBox(height: 6),

          // Les 2 dernières demandes. Cette partie se met à jour toute seule
          // quand une nouvelle demande est envoyée.
          Text('Dernières demandes', style: titleStyle),
          const SizedBox(height: 8),
          ValueListenableBuilder<List<RequestItem>>(
            valueListenable: RequestService.requests,
            builder: (context, requests, _) {
              return Column(
                children: [
                  for (final item in requests.take(2)) RequestTile(item: item),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
