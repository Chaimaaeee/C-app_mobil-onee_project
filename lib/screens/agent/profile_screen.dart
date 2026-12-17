
import 'package:flutter/material.dart';

import '../../models/agent.dart';
import '../../services/agent_service.dart';
import '../../widgets/logout_action.dart';
import '../../widgets/agent/info_section.dart';
import '../../widgets/agent/menu_tile.dart';
import '../../widgets/agent/profile_header.dart';
import 'edit_contact_screen.dart';

// Page "Profil" : informations de l'agent, contact, mot de passe, déconnexion.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // On écoute l'agent : si le téléphone change, la page se met à jour.
    return ValueListenableBuilder<Agent>(
      valueListenable: AgentService.current,
      builder: (context, agent, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ProfileHeader(agent: agent),

              const SizedBox(height: 16),

              InfoSection(
                title: 'Informations professionnelles',
                lines: {
                  'Grade': agent.role,
                  'Service': agent.service,
                  'Division': agent.division,
                  'Direction': agent.direction,
                  'Situation': agent.situation,
                },
              ),

              InfoSection(
                title: 'Contact',
                lines: {
                  'E-mail': agent.email,
                  'Téléphone': agent.telephone,
                  'Adresse': agent.adresse.isEmpty ? '—' : agent.adresse,
                },
                onEdit: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EditContactScreen(),
                  ),
                ),
              ),

              MenuTile(
                icon: Icons.logout,
                label: 'Se déconnecter',
                danger: true,
                onTap: () => confirmAndLogout(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
