import 'package:flutter/material.dart';

import '../../models/manager/manager_leave_request.dart';
import '../../models/manager/manager_request_status.dart';
import '../../utils/manager_format.dart';
import 'decision_buttons.dart';
import 'info_grid.dart';
import 'request_header.dart';

// Widget : la carte d'une demande de congé.
class LeaveCard extends StatelessWidget {
  final ManagerLeaveRequest leave;
  final VoidCallback onDetail;
  final VoidCallback onValidate;
  final VoidCallback onRefuse;

  const LeaveCard({
    super.key,
    required this.leave,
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
        children: [
          RequestHeader(
            nom: leave.agentName,
            initials: leave.initials,
            matricule: leave.matricule,
            status: leave.status,
          ),
          const SizedBox(height: 12),
          InfoGrid(items: [
            InfoItem('Suivi global', leave.suiviGlobal),
            InfoItem('Type de congé', leave.typeConge),
            InfoItem('Nombre de jours', '${leave.nombreJours} jours'),
            InfoItem('Date début', fmtDate(leave.dateDebut)),
            InfoItem('Date fin', fmtDate(leave.dateFin)),
            // remplacant et telephone peuvent être vides : on affiche un tiret.
            InfoItem('Remplaçant', leave.remplacant ?? '—'),
            InfoItem('Téléphone', leave.telephone ?? '—'),
          ]),
          const SizedBox(height: 12),
          DecisionButtons(
            pending: leave.status == ManagerRequestStatus.enAttente,
            onDetail: onDetail,
            onValidate: onValidate,
            onRefuse: onRefuse,
          ),
        ],
      ),
    );
  }
}