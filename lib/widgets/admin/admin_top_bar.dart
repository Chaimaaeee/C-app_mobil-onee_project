import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

class AdminTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback onLogout; // appelée quand on touche l'icône de déconnexion

  const AdminTopBar({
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
      // Trait fin en bas, comme la barre du bas.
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
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: colors.onSurface),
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