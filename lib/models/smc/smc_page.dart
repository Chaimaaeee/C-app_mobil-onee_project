import 'package:flutter/material.dart';

// Modèle : une page de l'espace SMC.
class SmcPage {
  final String title; // nom affiché dans la barre du haut
  final String label; // nom affiché dans la barre du bas
  final IconData icon;
  final bool showCount; // true : une pastille avec le nombre de demandes en attente

  const SmcPage({
    required this.title,
    required this.label,
    required this.icon,
    this.showCount = false,
  });
}

// Les 3 onglets de la barre du bas (dans l'ordre).
const List<SmcPage> smcPages = [
  SmcPage(
    title: 'Parc automobile',
    label: 'Parc automobile',
    icon: Icons.local_shipping_outlined,
  ),
  SmcPage(
    title: 'Demandes de mission',
    label: 'Demandes mission',
    icon: Icons.description_outlined,
    showCount: true,
  ),
  SmcPage(
    title: 'Affectations',
    label: 'Affectations',
    icon: Icons.people_outline,
  ),
];