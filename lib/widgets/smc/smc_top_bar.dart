import 'package:flutter/material.dart';

import '../../services/theme_service.dart'; // ton service de thème

// Barre du haut du SMC : à gauche l'icône du thème clair / sombre,
// à côté le nom de la page, à droite l'icône de déconnexion.
class SmcTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback onLogout;

  const SmcTopBar({super.key, required this.title, required this.onLogout});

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
        style: TextStyle(fontSize: 18, color: colors.onSurface),
      ),
      actions: [
        IconButton(
          tooltip: 'Déconnexion',
          icon: Icon(Icons.logout, color: colors.onSurfaceVariant),
          onPressed: onLogout,
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}