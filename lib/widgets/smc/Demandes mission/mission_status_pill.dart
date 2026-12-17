import 'package:flutter/material.dart';

import '../../../models/smc/smc_mission_request.dart';
import '../status_pill.dart';
import '../tone_colors.dart';

// Widget : le badge du statut d'une mission
// (En attente = jaune, Affectée = vert, Refusée = rouge).
class MissionStatusPill extends StatelessWidget {
  final SmcMissionStatus status;

  const MissionStatusPill({super.key, required this.status});

  SmcTone get _tone {
    switch (status) {
      case SmcMissionStatus.enAttente:
        return SmcTone.warning;
      case SmcMissionStatus.affectee:
        return SmcTone.success;
      case SmcMissionStatus.refusee:
        return SmcTone.danger;
    }
  }

  @override
  Widget build(BuildContext context) =>
      StatusPill(label: status.label, tone: _tone);
}