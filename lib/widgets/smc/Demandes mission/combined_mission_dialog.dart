import 'package:flutter/material.dart';

import '../../../models/smc/assign_outcome.dart';
import '../../../models/smc/smc_mission_request.dart';
import '../../../models/smc/vehicule.dart';
import '../../../services/smc/assignement_service.dart';
import '../../../services/smc/mission_request_service.dart';
import '../../../utils/manager_format.dart';
import 'smc_date_field.dart';
import '../smc_dialog_title.dart';
import '../../manager/refuse_dialog.dart';
import 'vehicle_dropdown.dart';

// Fenêtre "Mission combinée" : on coche les missions du même trajet à
// regrouper, on choisit les dates et un véhicule disponible.
// Renvoie AssignOutcome.assigned ou AssignOutcome.refused, ou null si annulé.
Future<AssignOutcome?> showCombinedMissionDialog(
  BuildContext context,
  SmcMissionRequest main,
) {
  return showDialog<AssignOutcome>(
    context: context,
    builder: (_) => _CombinedDialog(main: main),
  );
}

class _CombinedDialog extends StatefulWidget {
  final SmcMissionRequest main;

  const _CombinedDialog({required this.main});

  @override
  State<_CombinedDialog> createState() => _CombinedDialogState();
}

class _CombinedDialogState extends State<_CombinedDialog> {
  final Set<int> _cochees = {}; // identifiants des autres missions cochées
  late DateTime? _aller = widget.main.dateAller;
  late DateTime? _retour = widget.main.dateRetour;
  int? _vehicleId;
  String? _erreur;
  bool _busy = false;

  // Les autres missions cochées.
  List<SmcMissionRequest> get _selection => [
    for (final m in MissionRequestService.instance.combinableWith(widget.main))
      if (_cochees.contains(m.id)) m,
  ];

  // Véhicules libres sur la période choisie.
  List<Vehicle> get _vehicules {
    final a = _aller;
    final r = _retour;
    if (a == null || r == null || r.isBefore(a)) return const [];
    return AssignmentService.instance.availableVehicles(a, r);
  }

  // Quand les dates changent, la liste des véhicules change :
  // on oublie le véhicule choisi.
  void _changerDates({DateTime? aller, DateTime? retour}) {
    setState(() {
      if (aller != null) _aller = aller;
      if (retour != null) _retour = retour;
      _vehicleId = null;
      _erreur = null;
    });
  }

  Future<void> _affecter() async {
    if (_busy) return;
    setState(() => _busy = true);
    final erreur = await MissionRequestService.instance.assignCombined(
      main: widget.main,
      others: _selection,
      aller: _aller,
      retour: _retour,
      vehicleId: _vehicleId,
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
    if (_selection.isEmpty) {
      setState(() => _erreur = 'Sélectionnez au moins une autre mission.');
      return;
    }
    final toutes = [widget.main, ..._selection];
    final motif = await showRefuseDialog(
      context,
      agentNom: toutes.map((m) => m.agentName).join(', '),
    );
    if (motif == null || !mounted) return;
    setState(() => _busy = true);
    final failure = await MissionRequestService.instance.refuse(toutes, motif);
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
    final main = widget.main;
    final autres = MissionRequestService.instance.combinableWith(main);

    String ligne(SmcMissionRequest m) =>
        '${m.objet} | ${fmtDate(m.dateAller)} → ${fmtDate(m.dateRetour)}';

    return AlertDialog(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      title: const SmcDialogTitle('Mission combinée'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.primaryContainer,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.primary),
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Trajet : '),
                    TextSpan(
                      text: main.trajet,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                style: TextStyle(color: c.onPrimaryContainer),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Sélectionnez les missions du même trajet et de la même semaine :',
              style: TextStyle(fontSize: 13, color: c.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            // La mission principale : toujours cochée, non modifiable.
            _MissionCheck(
              titre: '${main.agentName} (principale)',
              sousTitre: ligne(main),
              value: true,
              onChanged: null,
            ),
            for (final m in autres) ...[
              const SizedBox(height: 8),
              _MissionCheck(
                titre: m.agentName,
                sousTitre: ligne(m),
                value: _cochees.contains(m.id),
                onChanged: (v) => setState(() {
                  if (v == true) {
                    _cochees.add(m.id);
                  } else {
                    _cochees.remove(m.id);
                  }
                  final selection = [widget.main, ..._selection];
                  _aller = selection.map((m) => m.dateAller).reduce((a, b) => a.isBefore(b) ? a : b);
                  _retour = selection.map((m) => m.dateRetour).reduce((a, b) => a.isAfter(b) ? a : b);
                  _vehicleId = null;
                  _erreur = null;
                }),
              ),
            ],
            const SizedBox(height: 18),
            SmcDateField(
              label: "Date d'aller *",
              value: _aller,
              onChanged: (d) => _changerDates(aller: d),
            ),
            const SizedBox(height: 18),
            SmcDateField(
              label: 'Date de retour *',
              value: _retour,
              onChanged: (d) => _changerDates(retour: d),
            ),
            const SizedBox(height: 18),
            VehicleDropdown(
              vehicles: _vehicules,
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

// Une ligne de la liste des missions : case à cocher, nom, détails.
class _MissionCheck extends StatelessWidget {
  final String titre;
  final String sousTitre;
  final bool value;
  final ValueChanged<bool?>? onChanged; // null : case non modifiable

  const _MissionCheck({
    required this.titre,
    required this.sousTitre,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    // Material (et non Container) : le ListTile peint son fond et ses
    // effets de clic dessus, donc ils restent visibles.
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c.outline),
      ),
      child: CheckboxListTile(
        dense: true,
        value: value,
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        title: Text(
          titre,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          sousTitre,
          style: TextStyle(fontSize: 11.5, color: c.onSurfaceVariant),
        ),
      ),
    );
  }
}
