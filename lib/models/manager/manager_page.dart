import 'package:flutter/material.dart';

// Modèle : une page de l'espace responsable.
class ManagerPage {
  final String title; // nom affiché dans la barre du haut
  final String label; // nom court affiché dans la barre du bas
  final IconData icon;
  final bool dotBadge; // true : simple point rouge, false : un nombre

  const ManagerPage({
    required this.title,
    required this.label,
    required this.icon,
    this.dotBadge = false,
  });
}

// Les 3 onglets de la barre du bas (dans l'ordre).
const List<ManagerPage> managerPages = [
  ManagerPage(
    title: 'Demandes de congé',
    label: 'Congés',
    icon: Icons.calendar_today_outlined,
  ),
  ManagerPage(
    title: 'Demandes de mission',
    label: 'Missions',
    icon: Icons.work_outline,
  ),
  ManagerPage(
    title: 'Notifications',
    label: 'Notifications',
    icon: Icons.notifications_none,
    dotBadge: true,
  ),
];