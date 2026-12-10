import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/user_role.dart';
import '../../widgets/admin/role_colors.dart';
import '../../widgets/admin/user_avatar.dart';
import '../../widgets/agent/info_section.dart';

// Écran : les informations d'un utilisateur.
// Il s'ouvre quand on touche une ligne de la liste des utilisateurs.
class AdminUserDetailScreen extends StatelessWidget {
  final AppUser user;

  const AdminUserDetailScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final roleColors = RoleColors.of(context, user);

    // Les comptes de connexion : les chefs et l'administrateur en ont deux.
    // (Le mot de passe n'est jamais affiché.)
    final comptes = <String, String>{
      if (user.role.hasTwoAccounts)
        user.role.managerAccountTitle: user.emailResponsable ?? '—',
      'Compte personnel': user.email,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Informations'),
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---------- En-tête : avatar, nom, rôle, matricule ----------
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.outline),
            ),
            child: Column(
              children: [
                UserAvatar(user: user, size: 68),
                const SizedBox(height: 12),
                Text(
                  user.nom,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                // Le rôle en toutes lettres, avec la couleur du rôle.
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: roleColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user.role.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: roleColors.foreground,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Matricule ${user.matricule}',
                  style:
                      TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),

          // ---------- Poste ----------
          InfoSection(
            title: 'Poste',
            lines: {
              'Service': user.service,
              'Division': user.division,
              'Responsable': user.responsable,
              'Situation': user.situation,
              'Solde congé': '${user.soldeConge} jours',
            },
          ),

          // ---------- Contact ----------
          InfoSection(
            title: 'Contact',
            lines: {'Téléphone': user.telephone},
          ),

          // ---------- Comptes de connexion ----------
          InfoSection(title: 'Comptes de connexion', lines: comptes),
        ],
      ),
    );
  }
}