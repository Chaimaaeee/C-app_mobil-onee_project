import 'package:flutter/material.dart';

import '../../../models/smc/assign_outcome.dart';
import '../../../models/smc/smc_mission_request.dart';
import '../../../services/smc/assignement_service.dart';
import '../../../services/smc/mission_request_service.dart';
import '../../../utils/manager_format.dart';
import '../smc_dialog_title.dart';
import '../../manager/refuse_dialog.dart';
import 'vehicle_dropdown.dart';

// Fenêtre "Affecter un véhicule" (mission personnelle).
// Renvoie AssignOutcome.assigned ou AssignOutcome.refused, ou null si annulé.
// Les règles (véhicules disponibles, enregistrement) viennent de MissionRequestService.
Future<AssignOutcome?> showAssignVehicleDialog(
  BuildContext context,
  SmcMissionRequest mission,
) {
  return showDialog<AssignOutcome>(
    context: context,
    builder: (_) => _AssignDialog(mission: mission),
  );
}

class _AssignDialog extends StatefulWidget {
  final SmcMissionRequest mission;

  const _AssignDialog({required this.mission});

  @override
  State<_AssignDialog> createState() => _AssignDialogState();
}

class _AssignDialogState extends State<_AssignDialog> {
  int? _vehicleId;
  String? _erreur;
  bool _busy = false;

  Future<void> _affecter() async {
    if (_busy) return;
    setState(() => _busy = true);
    final erreur = await MissionRequestService.instance.assignPersonal(
      widget.mission,
      _vehicleId,
    );
    if (!mounted) return;
    if (erreur != null) {
      setState(() { _erreur = erreur; _busy = false; });
      return;
    }
    Navigator.pop(context, AssignOutcome.assigned);
  }

  Future<void> _refuser() async {
    if (_busy) return;
    final m = widget.mission;
    final motif = await showRefuseDialog(
      context,
      agentNom: '${m.agentName} — ${m.objet}',
    );
    if (motif == null || !mounted) return;
    setState(() => _busy = true);
    final failure = await MissionRequestService.instance.refuse([m], motif);
    if (!mounted) return;
    if (failure != null) {
      setState(() { _erreur = failure; _busy = false; });
      return;
    }
    Navigator.pop(context, AssignOutcome.refused);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final m = widget.mission;
    final vehicles = AssignmentService.instance.availableVehicles(
      m.dateAller,
      m.dateRetour,
    );

    return AlertDialog(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      title: const SmcDialogTitle('Affecter un véhicule'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: m.agentName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: ' — ${m.objet}'),
                      ],
                    ),
                    style: TextStyle(fontSize: 13.5, color: c.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Trajet : ${m.trajet} | ${fmtDate(m.dateAller)} → ${fmtDate(m.dateRetour)}',
                    style: TextStyle(fontSize: 12, color: c.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            VehicleDropdown(
              vehicles: vehicles,
              value: _vehicleId,
              errorText: _erreur,
              onChanged: (id) => setState(() {
                _vehicleId = id;
                _erreur = null;
              }),
            ),
          ],
        ),
      ),
      actionsOverflowButtonSpacing: 8,
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text('Annuler', style: TextStyle(color: c.onSurfaceVariant)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: c.error,
            foregroundColor: c.onError,
          ),
          onPressed: _busy ? null : _refuser,
          child: const Text('Refuser'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: c.primary,
            foregroundColor: c.onPrimary,
          ),
          onPressed: _busy ? null : _affecter,
          child: Text(_busy ? 'Traitement...' : 'Valider'),
        ),
      ],
    );
  }
}
