import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/user_filter.dart';
import '../../services/user_service.dart';
import '../../widgets/admin/admin_search_field.dart';
import '../../widgets/admin/role_filter_chips.dart';
import '../../widgets/admin/user_tile.dart';
import 'admin_user_detail_screen.dart';
import 'admin_user_form_screen.dart';

// Page "Utilisateurs" de l'espace administrateur :
// le nombre de comptes, la recherche, les filtres et la liste.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _query = ''; // le texte recherché
  UserFilter _filter = UserFilter.tous; // le filtre choisi

  // Ouvre le formulaire d'ajout. Il renvoie true si un utilisateur a été ajouté.
  Future<void> _openForm() async {
    final messenger = ScaffoldMessenger.of(context);
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AdminUserFormScreen()),
    );
    if (added == true) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Utilisateur ajouté.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Scaffold transparent : il sert seulement à placer le bouton "Ajouter".
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      // On écoute la liste : elle se met à jour quand un compte change.
      body: ValueListenableBuilder<List<AppUser>>(
        valueListenable: UserService.users,
        builder: (context, all, _) {
          final list = UserService.filtered(query: _query, filter: _filter);

          return ListView(
            // 88 en bas : pour que le bouton ne cache pas la dernière ligne.
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
            children: [
              Text(
                '${all.length} comptes enregistrés',
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              AdminSearchField(
                hint: 'Rechercher…',
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 10),
              RoleFilterChips(
                selected: _filter,
                onSelected: (f) => setState(() => _filter = f),
              ),
              const SizedBox(height: 14),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Center(
                    child: Text(
                      'Aucun utilisateur trouvé',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                for (final user in list)
                  UserTile(
                    user: user,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminUserDetailScreen(user: user),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}