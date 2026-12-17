
import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/user_filter.dart';
import '../../services/user_service.dart';
import '../../widgets/admin/admin_search_field.dart';
import '../../widgets/admin/role_filter_chips.dart';
import '../../widgets/admin/user_tile.dart';
import 'admin_user_detail_screen.dart';
import 'admin_user_form_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _query = '';
  UserFilter _filter = UserFilter.tous;

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  // Charger les utilisateurs depuis Laravel.
  Future<void> _loadUsers() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      await UserService.loadUsers();

      if (!mounted) return;

      setState(() {
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  // Ouvrir le formulaire d'ajout.
  Future<void> _openForm() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminUserFormScreen(),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadUsers();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Utilisateur ajouté avec succès.'),
        ),
      );
    }
  }

  // Ouvrir les détails d'un utilisateur.
  Future<void> _openDetail(AppUser user) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminUserDetailScreen(user: user),
      ),
    );

    if (!mounted) return;

    await _loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading ? null : _openForm,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadUsers,
        child: ValueListenableBuilder<List<AppUser>>(
          valueListenable: UserService.users,
          builder: (context, all, _) {
            final list = UserService.filtered(
              query: _query,
              filter: _filter,
            );

            // Chargement initial.
            if (_loading && all.isEmpty) {
              return ListView(
                physics: AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: 220),
                  Center(child: CircularProgressIndicator()),
                  SizedBox(height: 16),
                  Center(
                    child: Text('Chargement des utilisateurs...'),
                  ),
                ],
              );
            }

            // Erreur de chargement.
            if (_error != null && all.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 100),
                  Icon(
                    Icons.cloud_off,
                    size: 50,
                    color: colors.error,
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      'Impossible de charger les utilisateurs.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: FilledButton.icon(
                      onPressed: _loadUsers,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
                    ),
                  ),
                ],
              );
            }

            // Liste des utilisateurs.
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
              children: [
                Text(
                  '${all.length} personnes enregistrées',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Actualisation impossible : $_error',
                    style: TextStyle(
                      color: colors.error,
                      fontSize: 12,
                    ),
                  ),
                ],

                if (_loading) ...[
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(),
                ],

                const SizedBox(height: 10),

                AdminSearchField(
                  hint: 'Rechercher...',
                  onChanged: (value) {
                    setState(() {
                      _query = value;
                    });
                  },
                ),

                const SizedBox(height: 10),

                RoleFilterChips(
                  selected: _filter,
                  onSelected: (filter) {
                    setState(() {
                      _filter = filter;
                    });
                  },
                ),

                const SizedBox(height: 14),

                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Center(
                      child: Text(
                        all.isEmpty
                            ? 'Aucun utilisateur enregistré'
                            : 'Aucun utilisateur trouvé',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  for (final user in list)
                    UserTile(
                      user: user,
                      onTap: () => _openDetail(user),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}
