import 'package:flutter/material.dart';

// Fenêtre de confirmation (suppression d'un véhicule, déconnexion…).
// Renvoie true si l'utilisateur confirme.
// destructive = true : le bouton de confirmation est rouge.
Future<bool> showSmcConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = true,
}) async {
  final c = Theme.of(context).colorScheme;

  final resultat = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      title: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      content: Text(message, style: TextStyle(color: c.onSurfaceVariant)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Annuler', style: TextStyle(color: c.onSurfaceVariant)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: destructive ? c.error : c.primary,
            foregroundColor: destructive ? c.onError : c.onPrimary,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );

  return resultat ?? false;
}