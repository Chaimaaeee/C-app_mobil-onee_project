import 'package:flutter/material.dart';

// Widget : champ de recherche (matricule, marque…).
class SmcSearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;

  const SmcSearchField({super.key, required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: c.onSurfaceVariant),
        prefixIcon: Icon(Icons.search, color: c.onSurfaceVariant),
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.primary, width: 1.5),
        ),
      ),
    );
  }
}