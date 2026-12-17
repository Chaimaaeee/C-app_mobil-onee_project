import 'package:flutter/material.dart';

import '../../../utils/manager_format.dart';
import '../smc_field_decoration.dart';

// Widget : un champ date. Toucher le champ ouvre le calendrier.
class SmcDateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  const SmcDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  Future<void> _choisir(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date != null) onChanged(date);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _choisir(context),
      child: InputDecorator(
        isEmpty: value == null,
        decoration: smcFieldDecoration(context, label: label, hint: 'jj/mm/aaaa')
            .copyWith(
          suffixIcon: Icon(Icons.calendar_today_outlined,
              size: 18, color: c.onSurfaceVariant),
        ),
        child: Text(
          value == null ? '' : fmtDate(value!),
          style: TextStyle(color: c.onSurface),
        ),
      ),
    );
  }
}