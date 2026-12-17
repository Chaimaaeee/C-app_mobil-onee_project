import 'package:flutter/material.dart';

import '../../../models/smc/vehicule_assignement.dart';
import '../../../utils/manager_format.dart';
import '../../manager/info_grid.dart';
import '../status_pill.dart';
import '../tone_colors.dart';

// Widget : la carte d'une affectation (agent, véhicule, mission, dates).
class AssignmentCard extends StatelessWidget {
  final VehicleAssignment assignment;

  const AssignmentCard({super.key, required this.assignment});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final a = assignment;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.outline),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: c.primaryContainer,
                child: Text(
                  initialsOf(a.agentName),
                  style: TextStyle(
                    color: c.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  a.agentName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.onSurface,
                  ),
                ),
              ),
              if (a.combined)
                const StatusPill(
                  label: 'Combinée',
                  tone: SmcTone.info,
                  icon: Icons.link,
                ),
            ],
          ),
          const SizedBox(height: 12),
          InfoGrid(items: [
            InfoItem('Matricule véhicule', a.vehicleMatricule),
            InfoItem('Marque', a.vehicleMarque),
            InfoItem('Mission', a.objet),
            InfoItem('Date aller', fmtDate(a.dateAller)),
            InfoItem('Date retour', fmtDate(a.dateRetour)),
          ]),
        ],
      ),
    );
  }
}