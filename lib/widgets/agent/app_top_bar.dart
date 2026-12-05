import 'package:flutter/material.dart';

import '../../models/app_notification.dart';
import '../../services/notification_service.dart';
import '../../services/theme_service.dart';

// Barre du haut :
//  - à gauche : l'icône du thème, puis le nom de la page
//  - à droite : la cloche des notifications (avec une pastille si non lues)
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback onNotificationsTap;

  const AppTopBar({
    super.key,
    required this.title,
    required this.onNotificationsTap,
  });

  // Hauteur de la barre (obligatoire quand on crée sa propre AppBar).
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor: colors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      // Trait de séparation en bas de la barre.
      shape: Border(bottom: BorderSide(color: colors.outline)),
      // À gauche : bouton du thème (lune en mode clair, soleil en mode sombre).
      leading: IconButton(
        tooltip: 'Changer de mode',
        icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
        onPressed: ThemeService.toggle,
      ),
      // À côté : le nom de la page.
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: colors.onSurface,
        ),
      ),
      // À droite : la cloche avec la pastille.
      actions: [
        // On écoute les notifications : la pastille se met à jour toute seule
        // quand une notification est lue ou qu'une nouvelle arrive.
        ValueListenableBuilder<List<AppNotification>>(
          valueListenable: NotificationService.notifications,
          builder: (context, list, _) {
            final unread = list.where((n) => !n.read).length;

            return IconButton(
              tooltip: 'Notifications',
              onPressed: onNotificationsTap,
              icon: Badge(
                // La pastille n'apparaît que s'il y a des notifications non lues.
                isLabelVisible: unread > 0,
                // Le nombre (9+ si plus de 9).
                label: Text(unread > 9 ? '9+' : '$unread'),
                child: const Icon(Icons.notifications_none),
              ),
            );
          },
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}