import 'package:flutter/material.dart';

import '../../../models/smc/vehicule.dart';
import '../smc_field_decoration.dart';

// Widget : la liste déroulante "Véhicule à assigner".
// Elle ne montre que les véhicules disponibles (la liste vient du contrôleur).
class VehicleDropdown extends StatelessWidget {
  final List<Vehicle> vehicles;
  final int? value;
  final ValueChanged<int?> onChanged;
  final String? errorText;

  const VehicleDropdown({
    super.key,
    required this.vehicles,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    // Aucun véhicule libre : on le dit au lieu de montrer une liste vide.
    if (vehicles.isEmpty) {
      return InputDecorator(
        decoration: smcFieldDecoration(context, label: 'Véhicule à assigner *')
            .copyWith(errorText: errorText),
        child: Text(
          'Aucun véhicule disponible à ces dates',
          style: TextStyle(color: c.error),
        ),
      );
    }

    return InputDecorator(
      isEmpty: value == null,
      decoration: smcFieldDecoration(
        context,
        label: 'Véhicule à assigner *',
        hint: '-- Sélectionnez un véhicule --',
      ).copyWith(errorText: errorText),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: vehicles.any((v) => v.id == value) ? value : null,
          isExpanded: true,
          isDense: true,
          dropdownColor: c.surface,
          items: [
            for (final v in vehicles)
              DropdownMenuItem(
                value: v.id,
                child: Text(
                  '${v.matricule} — ${v.marqueModele}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}