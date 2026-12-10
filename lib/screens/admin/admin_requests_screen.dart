import 'package:flutter/material.dart';

// Page "Demandes" (espace administrateur).
// Fichier autonome : pour l'instant, seulement le nom de la page.
class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return Center(
      child: Text(
        'Demandes',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: c.onSurface,
        ),
      ),
    );
  }
}