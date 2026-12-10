import 'package:flutter/material.dart';

import '../../models/app_user.dart';

// Les couleurs d'un utilisateur selon son rôle :
// les chefs en bleu ciel, tous les autres en bleu.
class RoleColors {
  final Color background;
  final Color foreground;

  const RoleColors(this.background, this.foreground);

  factory RoleColors.of(BuildContext context, AppUser user) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (user.isChef) {
      return isDark
          ? const RoleColors(Color(0xFF12394F), Color(0xFF6CC4EE))
          : const RoleColors(Color(0xFFDFF1FA), Color(0xFF0B78B0));
    }
    return RoleColors(colors.primaryContainer, colors.onPrimaryContainer);
  }
}