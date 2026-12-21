import 'package:flutter/material.dart';

import '../../models/manager/manager_request_status.dart';
import '../../models/manager/manager_mission_request.dart';
import '../../services/manager_service.dart';
import '../../utils/manager_format.dart';
import '../../widgets/manager/manager_filter_bar.dart';
import '../../widgets/manager/info_grid.dart';
import '../../widgets/manager/mission_card.dart';
import '../../widgets/manager/refuse_dialog.dart';
import '../../widgets/manager/request_detail_sheet.dart';

// Page "Demandes de mission" : filtres et liste des demandes à traiter.
class ManagerMissionsScreen extends StatefulWidget {
  const ManagerMissionsScreen({super.key});

  @override
  State<ManagerMissionsScreen> createState() => ManagerMissionsScreenState();
}

class ManagerMissionsScreenState extends State<ManagerMissionsScreen> {
  ManagerRequestFilter _filter = ManagerRequestFilter.toutes;

  bool openRequest(int id) {
    final item = ManagerService.instance.missions.where((r) => r.id == id).firstOrNull;
    if (item == null) return false;
    setState(() => _filter = ManagerRequestFilter.toutes);
    _detail(item);
    return true;
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _valider(ManagerMissionRequest m) async {
    try {
      await ManagerService.instance.decideMission(m.id, valider: true);
    } catch (e) {
      if (mounted) _message(e.toString());
      return;
    }
    if (!mounted) return;
    _message('Demande de ${m.agentName} acceptée.');
  }

  Future<void> _refuser(ManagerMissionRequest m) async {
    final motif = await showRefuseDialog(context, agentNom: m.agentName);
    if (motif == null || !mounted) return;
    try {
      await ManagerService.instance.decideMission(
        m.id,
        valider: false,
        motif: motif,
      );
    } catch (e) {
      if (mounted) _message(e.toString());
      return;
    }
    if (!mounted) return;
    _message('Demande de ${m.agentName} refusée.');
  }

  // Fenêtre de détail : infos de l'agent, détails de la mission, description.
  void _detail(ManagerMissionRequest m) {
    showRequestDetail(
      context,
      title: 'Demande de mission — ${m.agentName}',
      sections: [
        DetailSection("Informations sur l'agent", [
          InfoItem('Grade', m.grade),
          InfoItem('Service', m.service),
          InfoItem('Division', m.division),
          InfoItem('Matricule', m.matricule),
          InfoItem('Situation', m.situation),
          InfoItem('Date de demande', fmtDateTime(m.dateDemande)),
          InfoItem('Suivi global', m.suiviGlobal),
        ]),
        DetailSection('Détails de la mission', [
          InfoItem('Objet', m.objet),
          InfoItem('Trajet', m.trajet),
          InfoItem('Date aller', fmtDate(m.dateAller)),
          InfoItem('Date retour', fmtDate(m.dateRetour)),
          InfoItem('Moyen de transport', m.transport),
        ]),
      ],
      descriptionTitle: 'Description / motif',
      description: m.observations,
      motifRefus: m.motifRefus,
      pending: m.status == ManagerRequestStatus.enAttente,
      onValidate: () => _valider(m),
      onRefuse: () => _refuser(m),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: ManagerService.instance,
      builder: (context, _) {
        final liste = ManagerService.instance.missions
            .where((m) => _filter.accepts(m.status))
            .toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DecisionFilterBar(
              selected: _filter,
              onSelected: (f) => setState(() => _filter = f),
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
              MissionCard(
                mission: m,
                onDetail: () => _detail(m),
                onValidate: () => _valider(m),
                onRefuse: () => _refuser(m),
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}
