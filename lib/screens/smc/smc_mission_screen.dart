import 'package:flutter/material.dart';

import '../../models/smc/assign_outcome.dart';
import '../../models/smc/smc_mission_request.dart';
import '../../services/smc/mission_request_service.dart';
import '../../widgets/smc/Demandes mission/assign_vehicle_dialog.dart';
import '../../widgets/smc/Demandes mission/combined_mission_dialog.dart';
import '../../widgets/smc/Demandes mission/mission_detail_sheet.dart';
import '../../widgets/smc/Demandes mission/mission_request_card.dart';
import '../../widgets/smc/Demandes mission/mission_type_dialog.dart';
import '../../widgets/smc/Demandes mission/smc_filter_bar.dart';

// Page "Demandes de mission" : les missions validées par la hiérarchie
// qui ont besoin d'un véhicule. Traiter une mission :
// 1) choix du type (personnelle ou combinée), 2) choix du véhicule disponible.
class SmcMissionsScreen extends StatefulWidget {
  const SmcMissionsScreen({super.key});

  @override
  State<SmcMissionsScreen> createState() => _SmcMissionsScreenState();
}

class _SmcMissionsScreenState extends State<SmcMissionsScreen> {
  SmcMissionFilter _filtre = SmcMissionFilter.toutes;

  void _message(String texte) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _traiter(SmcMissionRequest m) async {
    final type = await showMissionTypeDialog(
      context,
      m,
      combinable: MissionRequestService.instance.isCombinable(m),
    );
    if (type == null || !mounted) return;

    final resultat = type == MissionType.personnelle
        ? await showAssignVehicleDialog(context, m)
        : await showCombinedMissionDialog(context, m);
    if (resultat == null || !mounted) return;

    _message(resultat == AssignOutcome.assigned
        ? 'Véhicule affecté à la mission.'
        : 'Affectation refusée.');
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: MissionRequestService.instance,
      builder: (context, _) {
        final service = MissionRequestService.instance;
        final liste = service.missionsFor(_filtre);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SmcFilterBar<SmcMissionFilter>(
              values: SmcMissionFilter.values,
              labelOf: (f) => f.label,
              selected: _filtre,
              onSelected: (f) => setState(() => _filtre = f),
            ),
            const SizedBox(height: 12),
            if (liste.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                  child: Text(
                    'Aucune demande',
                    style: TextStyle(color: c.onSurfaceVariant),
                  ),
                ),
              ),
            for (final m in liste) ...[
              MissionRequestCard(
                mission: m,
                combinable: service.isCombinable(m),
                onDetail: () => showMissionDetail(context, m),
                onProcess: () => _traiter(m),
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}