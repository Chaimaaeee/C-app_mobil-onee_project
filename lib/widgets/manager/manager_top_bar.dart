import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

// Barre du haut du responsable : à gauche l'icône du thème clair / sombre,
// à côté le nom de la page, et à droite l'icône de déconnexion.
// Même style que les autres barres de l'application.
class ManagerTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback onLogout; // appelée quand on touche l'icône de déconnexion

  const ManagerTopBar({
    super.key,
    required this.title,
    required this.onLogout,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sombre = theme.brightness == Brightness.dark;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: Border(bottom: BorderSide(color: colors.outline)),
      titleSpacing: 0,
      leading: IconButton(
        tooltip: sombre ? 'Mode clair' : 'Mode sombre',
        icon: Icon(
          sombre ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          color: colors.onSurface,
        ),
        onPressed: ThemeService.toggle,
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 16, color: colors.onSurface),
      ),
      // À droite : l'icône de déconnexion.
      actions: [
        IconButton(
          tooltip: 'Se déconnecter',
          icon: Icon(Icons.logout, color: colors.onSurfaceVariant),
          onPressed: onLogout,
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}