import 'package:flutter/material.dart';

// Modèle : une page de l'espace administrateur (titre + icônes).
class AdminPage {
  final String title;
  final IconData icon; // icône non sélectionnée
  final IconData selectedIcon; // icône quand l'onglet est actif

  const AdminPage({
    required this.title,
    required this.icon,
    required this.selectedIcon,
  });
}

// Les 3 onglets de la barre du bas (dans l'ordre).
const List<AdminPage> adminPages = [
  AdminPage(
    title: 'Utilisateurs',
    icon: Icons.people_outline,
    selectedIcon: Icons.people,
  ),
  AdminPage(
    title: 'Structure',
    icon: Icons.account_tree_outlined,
    selectedIcon: Icons.account_tree,
  ),
  AdminPage(
    title: 'Demandes',
    icon: Icons.assignment_outlined,
    selectedIcon: Icons.assignment,
  ),
];