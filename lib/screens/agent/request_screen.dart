import 'package:flutter/material.dart';

import '../../services/agent_service.dart';
import '../../widgets/agent/choice_card.dart';
import 'leave_form_screen.dart';
import 'mission_form_screen.dart';

// Page "Demander" : on choisit d'abord le type de demande,
// puis le formulaire s'ouvre.
class RequestScreen extends StatelessWidget {
  const RequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final agent = AgentService.agent;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Que souhaitez-vous demander ?',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: colors.onSurface)),
          const SizedBox(height: 4),
          Text('Choisissez le type de demande à soumettre.',
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
          const SizedBox(height: 14),
          ChoiceCard(
            icon: Icons.calendar_today_outlined,
            title: 'Demande de congé',
            subtitle: 'Annuel, maladie, exceptionnel',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LeaveFormScreen()),
            ),
          ),
          ChoiceCard(
            icon: Icons.place_outlined,
            title: 'Ordre de mission',
            subtitle: 'Déplacement, véhicule de service',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MissionFormScreen()),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Solde de congés disponible : ${agent.soldeDisponible} jours sur ${agent.soldeAnnuel}',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
