import 'package:flutter/material.dart';

import '../../models/manager/manager_mission_request.dart';
import '../../models/manager/manager_request_status.dart';
import '../../utils/manager_format.dart';
import 'decision_buttons.dart';
import 'info_grid.dart';
import 'request_header.dart';

// Widget : la carte d'une demande de mission.
class MissionCard extends StatelessWidget {
  final ManagerMissionRequest mission;
  final VoidCallback onDetail;
  final VoidCallback onValidate;
  final VoidCallback onRefuse;

  const MissionCard({
    super.key,
    required this.mission,
    required this.onDetail,
    required this.onValidate,
    required this.onRefuse,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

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
          RequestHeader(
            nom: mission.agentName,
            initials: mission.initials,
            matricule: mission.matricule,
            status: mission.status,
          ),
          const SizedBox(height: 12),
          InfoGrid(items: [
            InfoItem('Suivi global', mission.suiviGlobal),
            InfoItem('Objet', mission.objet),
            InfoItem('Trajet', mission.trajet),
            InfoItem('Date aller', fmtDate(mission.dateAller)),
            InfoItem('Date retour', fmtDate(mission.dateRetour)),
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
          DecisionButtons(
            pending: mission.status == ManagerRequestStatus.enAttente,
            onDetail: onDetail,
            onValidate: onValidate,
            onRefuse: onRefuse,
          ),
        ],
      ),
    );
  }
}