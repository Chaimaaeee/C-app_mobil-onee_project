import 'package:flutter/material.dart';

import '../../../models/smc/smc_mission_request.dart';
import '../../../utils/manager_format.dart';
import 'mission_status_pill.dart';
import '../../manager/info_grid.dart';
import '../status_pill.dart';
import '../tone_colors.dart';

// Widget : la carte d'une demande de mission.
// Combinable : une autre mission en attente a le même trajet.
// Les boutons : Voir détail, et Traiter (seulement si la mission est en attente).
class MissionRequestCard extends StatelessWidget {
  final SmcMissionRequest mission;
  final bool combinable;
  final VoidCallback onDetail;
  final VoidCallback onProcess;

  const MissionRequestCard({
    super.key,
    required this.mission,
    required this.combinable,
    required this.onDetail,
    required this.onProcess,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final forme = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final enAttente = mission.status == SmcMissionStatus.enAttente;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: c.primaryContainer,
                child: Text(
                  mission.initials,
                  style: TextStyle(
                    color: c.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.agentName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: c.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Mat. ${mission.matricule}',
                      style: TextStyle(fontSize: 12, color: c.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (combinable) ...[
                    const StatusPill(
                      label: 'Combinable',
                      tone: SmcTone.info,
                      icon: Icons.link,
                    ),
                    const SizedBox(height: 4),
                  ],
                  MissionStatusPill(status: mission.status),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          InfoGrid(items: [
            InfoItem('Objet', mission.objet),
            InfoItem('Trajet', mission.trajet),
            InfoItem('Date aller', fmtDate(mission.dateAller)),
            InfoItem('Date retour', fmtDate(mission.dateRetour)),
            if (mission.vehicleLabel != null) InfoItem('Véhicule', mission.vehicleLabel!),
            if (mission.motifRefus != null) InfoItem('Motif du refus', mission.motifRefus!),
          ]),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Observations : ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: mission.observations),
              ],
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, height: 1.4, color: c.onSurface),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.primary,
                    side: BorderSide(color: c.primary, width: 1.5),
                    minimumSize: const Size.fromHeight(44),
                    shape: forme,
                  ),
                  onPressed: onDetail,
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Voir détail',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
              if (enAttente) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: successSolid(context),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(44),
                      shape: forme,
                    ),
                    onPressed: onProcess,
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Traiter',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}