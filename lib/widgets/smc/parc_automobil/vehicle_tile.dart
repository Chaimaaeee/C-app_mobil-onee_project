import 'package:flutter/material.dart';

import '../../../models/smc/vehicule.dart';
import '../status_pill.dart';
import '../tone_colors.dart';

// Widget : une ligne de la liste des véhicules
// (matricule, marque et modèle, situation, Modifier, Supprimer).
class VehicleTile extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const VehicleTile({
    super.key,
    required this.vehicle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final dispo = vehicle.situation == VehicleStatus.disponible;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: c.primaryContainer,
            child: Icon(Icons.directions_car_outlined,
                color: c.onPrimaryContainer, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle.matricule,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: c.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  vehicle.marqueModele,
                  style: TextStyle(fontSize: 13, color: c.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                StatusPill(
                  label: vehicle.situation.label,
                  tone: dispo ? SmcTone.success : SmcTone.warning,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Modifier',
            icon: Icon(Icons.edit_outlined, color: c.onSurfaceVariant, size: 22),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Supprimer',
            icon: Icon(Icons.delete_outline, color: c.error, size: 22),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}