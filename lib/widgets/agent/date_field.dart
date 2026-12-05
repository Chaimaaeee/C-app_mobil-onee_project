import 'package:flutter/material.dart';

import '../../utils/format_utils.dart';
import 'field_decoration.dart';

// Widget : un champ "date". Quand on le touche, le calendrier s'ouvre.
class DateField extends StatelessWidget {
  final String label;
  final DateTime? value; // la date choisie (null = rien choisi)
  final ValueChanged<DateTime> onPicked; // appelée quand on choisit une date
  final String? Function(DateTime?)? validator; // règle de validation (facultative)

  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onPicked,
    this.validator,
  });

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      // La clé change quand la date change : le champ se met à jour.
      key: ValueKey(value),
      initialValue: value == null ? '' : formatDate(value!),
      readOnly: true, // on ne tape pas, on choisit dans le calendrier
      onTap: () => _pick(context),
      decoration: fieldDecoration(
        label: label,
        suffixIcon: const Icon(Icons.calendar_today_outlined),
      ),
      validator: (_) {
        if (validator != null) return validator!(value);
        return value == null ? 'Choisissez une date' : null;
      },
    );
  }
}