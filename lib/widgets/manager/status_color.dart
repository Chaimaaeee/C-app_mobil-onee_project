import 'package:flutter/material.dart';

import '../../models/manager/manager_request_status.dart';

// Couleurs des statuts. Ton thème n'a pas de vert ni de jaune :
// ils sont définis ici, une version pour le mode clair et une pour le sombre.
// Le rouge (refusée) vient de la couleur "error" de ton thème.
class StatusStyle {
  final Color fond;
  final Color texte;

  const StatusStyle(this.fond, this.texte);
}

StatusStyle statusStyle(BuildContext context, ManagerRequestStatus status) {
  final theme = Theme.of(context);
  final sombre = theme.brightness == Brightness.dark;

  switch (status) {
    case ManagerRequestStatus.validee:
      return sombre
          ? const StatusStyle(Color(0xFF1E3A28), Color(0xFF8FD3A4))
          : const StatusStyle(Color(0xFFE3F1E6), Color(0xFF1E6B34));
    case ManagerRequestStatus.refusee:
      return StatusStyle(
        theme.colorScheme.error.withAlpha(36),
        theme.colorScheme.error,
      );
    case ManagerRequestStatus.enAttente:
      return sombre
          ? const StatusStyle(Color(0xFF4A3A12), Color(0xFFF2C46D))
          : const StatusStyle(Color(0xFFFBEBCE), Color(0xFF7A4E00));
  }
}

// Vert du bouton "Valider".
Color validateColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF2E7D4A)
        : const Color(0xFF1E6B34);