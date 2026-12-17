import 'package:flutter/material.dart';

import '../../models/manager/manager_notification.dart';

// Couleur du trait à gauche d'une notification :
// - nouvelle demande à traiter : bleu foncé
// - validation ou refus : bleu clair
Color notificationBarColor(BuildContext context, ManagerNotificationType type) {
  final theme = Theme.of(context);
  final c = theme.colorScheme;
  final sombre = theme.brightness == Brightness.dark;

  // En mode clair : le bleu clair est un bleu ciel, le bleu foncé est
  // le bleu principal de ton thème. En mode sombre, c'est l'inverse
  // pour que les deux restent visibles sur le fond noir.
  final clair = sombre ? c.primary : const Color(0xFF5BA8DC);
  final fonce = sombre ? const Color(0xFF3F7CC4) : c.primary;

  return type == ManagerNotificationType.nouvelleDemande ? fonce : clair;
}