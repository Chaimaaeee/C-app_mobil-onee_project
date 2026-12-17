import 'package:flutter/material.dart';

import '../../../models/manager/manager_request_status.dart';
import '../manager/status_color.dart'; // StatusStyle, statusStyle, validateColor

// Les "tons" des badges du SMC. Les couleurs ne sont PAS redéfinies ici :
// elles viennent de widgets/manager/status_colors.dart (un seul endroit
// pour le vert, le jaune et le rouge, en mode clair et sombre).
enum SmcTone { success, warning, danger, info }

StatusStyle toneStyle(BuildContext context, SmcTone tone) {
  switch (tone) {
    case SmcTone.success:
      return statusStyle(context, ManagerRequestStatus.validee);
    case SmcTone.warning:
      return statusStyle(context, ManagerRequestStatus.enAttente);
    case SmcTone.danger:
      return statusStyle(context, ManagerRequestStatus.refusee);
    case SmcTone.info:
      final c = Theme.of(context).colorScheme;
      return StatusStyle(c.primaryContainer, c.onPrimaryContainer);
  }
}

// Vert des boutons principaux (Traiter, Affecter…).
Color successSolid(BuildContext context) => validateColor(context);