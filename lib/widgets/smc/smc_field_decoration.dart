import 'package:flutter/material.dart';

// Style commun des champs des formulaires SMC (couleurs du thème).
InputDecoration smcFieldDecoration(
  BuildContext context, {
  required String label,
  String? hint,
}) {
  final c = Theme.of(context).colorScheme;

  OutlineInputBorder bordure(Color couleur, [double epaisseur = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: couleur, width: epaisseur),
    );
  }

  return InputDecoration(
    labelText: label,
    hintText: hint,
    hintStyle: TextStyle(color: c.onSurfaceVariant),
    labelStyle: TextStyle(color: c.onSurfaceVariant),
    floatingLabelBehavior: FloatingLabelBehavior.always,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    enabledBorder: bordure(c.outline),
    focusedBorder: bordure(c.primary, 1.5),
    errorBorder: bordure(c.error),
    focusedErrorBorder: bordure(c.error, 1.5),
  );
}