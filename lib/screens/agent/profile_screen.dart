import 'package:flutter/material.dart';

import '../../models/agent.dart';
import '../../services/agent_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/agent/info_section.dart';
import '../../widgets/agent/menu_tile.dart';
import '../../widgets/agent/profile_header.dart';
import 'edit_contact_screen.dart';
import '../log/login_screen.dart';

// Page "Profil" : informations de l'agent, contact, mot de passe, déconnexion.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Demande confirmation avant de déconnecter l'agent.
  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text(
            'Vous devrez saisir à nouveau votre e-mail et votre mot de passe.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await AuthService.logout();
    if (!context.mounted) return;
    // On revient à la page de connexion et on efface les pages précédentes.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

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
                  MaterialPageRoute(builder: (_) => const EditContactScreen()),
                ),
              ),

           
              MenuTile(
                icon: Icons.logout,
                label: 'Se déconnecter',
                danger: true,
                onTap: () => _logout(context),
              ),
            ],
          ),
        );
      },
    );
  }
}