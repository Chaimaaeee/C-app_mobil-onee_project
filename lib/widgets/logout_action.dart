import 'package:flutter/material.dart';

import '../screens/log/login_screen.dart';
import '../services/auth_service.dart';

// Déconnexion, utilisable depuis n'importe quel écran
// (espace administrateur, espace responsable...).
//  1. une fenêtre demande confirmation ;
//  2. si on confirme, la personne connectée est effacée ;
//  3. on revient à la page de connexion, en effaçant toutes les pages
//     précédentes (le bouton retour ne ramène plus dans l'application).
Future<void> confirmAndLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Se déconnecter ?'),
      content: const Text(
          'Vous devrez saisir à nouveau votre e-mail et votre mot de passe.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Se déconnecter'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;

  await AuthService.logout();
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}