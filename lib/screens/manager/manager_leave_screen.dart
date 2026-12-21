import 'package:flutter/material.dart';

import '../../models/manager/manager_request_status.dart';
import '../../models/manager/manager_leave_request.dart';
import '../../services/manager_service.dart';
import '../../utils/manager_format.dart';
import '../../widgets/manager/manager_filter_bar.dart';
import '../../widgets/manager/info_grid.dart';
import '../../widgets/manager/leave_card.dart';
import '../../widgets/manager/refuse_dialog.dart';
import '../../widgets/manager/request_detail_sheet.dart';

// Page "Demandes de congé" : filtres et liste des demandes à traiter.
class ManagerLeavesScreen extends StatefulWidget {
  const ManagerLeavesScreen({super.key});

  @override
  State<ManagerLeavesScreen> createState() => ManagerLeavesScreenState();
}

class ManagerLeavesScreenState extends State<ManagerLeavesScreen> {
  ManagerRequestFilter _filter = ManagerRequestFilter.toutes;

  bool openRequest(int id) {
    final item = ManagerService.instance.leaves.where((r) => r.id == id).firstOrNull;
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

  Future<void> _valider(ManagerLeaveRequest l) async {
    try {
      await ManagerService.instance.decideLeave(l.id, valider: true);
    } catch (e) {
      if (mounted) _message(e.toString());
      return;
    }
    if (!mounted) return;
    _message('Demande de ${l.agentName} acceptée.');
  }

  Future<void> _refuser(ManagerLeaveRequest l) async {
    final motif = await showRefuseDialog(context, agentNom: l.agentName);
    if (motif == null || !mounted) return;
    try {
      await ManagerService.instance.decideLeave(
        l.id,
        valider: false,
        motif: motif,
      );
    } catch (e) {
      if (mounted) _message(e.toString());
      return;
    }
    if (!mounted) return;
    _message('Demande de ${l.agentName} refusée.');
  }

  // Fenêtre de détail : infos de l'agent, détails du congé, motif.
  void _detail(ManagerLeaveRequest l) {
    showRequestDetail(
      context,
      title: 'Demande de congé — ${l.agentName}',
      sections: [
        DetailSection("Informations sur l'agent", [
          InfoItem('Grade', l.grade),
          InfoItem('Service', l.service),
          InfoItem('Division', l.division),
          InfoItem('Matricule', l.matricule),
          InfoItem('Situation', l.situation),
          InfoItem('Date de demande', fmtDateTime(l.dateDemande)),
          InfoItem('Suivi global', l.suiviGlobal),
        ]),
        DetailSection('Détails du congé', [
          InfoItem('Type de congé', l.typeConge),
          InfoItem('Nombre de jours', '${l.nombreJours} jours'),
          InfoItem('Date de début', fmtDate(l.dateDebut)),
          InfoItem('Date de fin', fmtDate(l.dateFin)),
          InfoItem('Remplaçant', l.remplacant ?? '—'),
          InfoItem('Téléphone', l.telephone ?? '—'),
          InfoItem('Adresse', l.adresse ?? '—'),
          InfoItem('Solde disponible', '${l.soldeDisponible} jours'),
        ]),
      ],
      descriptionTitle: 'Description / motif',
      description: l.motif,
      motifRefus: l.motifRefus,
      pending: l.status == ManagerRequestStatus.enAttente,
      onValidate: () => _valider(l),
      onRefuse: () => _refuser(l),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    // ListenableBuilder : la page se met à jour toute seule après une décision.
    return ListenableBuilder(
      listenable: ManagerService.instance,
      builder: (context, _) {
        final liste = ManagerService.instance.leaves
            .where((l) => _filter.accepts(l.status))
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
            for (final l in liste) ...[
              LeaveCard(
                leave: l,
                onDetail: () => _detail(l),
                onValidate: () => _valider(l),
                onRefuse: () => _refuser(l),
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}
