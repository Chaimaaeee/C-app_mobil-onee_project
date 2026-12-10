import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

// Barre du haut du responsable : à gauche l'icône du thème clair / sombre,
// à côté le nom de la page. Même style que les autres barres de l'application.
class ManagerTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const ManagerTopBar({super.key, required this.title});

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
    );
  }
}