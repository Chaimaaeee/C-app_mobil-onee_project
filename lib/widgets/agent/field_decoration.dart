
import 'package:flutter/material.dart';
 
// Style commun de tous les champs de formulaire (bordure arrondie).
// Pour changer l'apparence des champs, il suffit de modifier ici.
InputDecoration fieldDecoration({
  required String label,
  String? hint,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    suffixIcon: suffixIcon,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  );
}