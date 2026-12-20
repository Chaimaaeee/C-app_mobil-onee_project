import 'package:flutter/material.dart';

import '../../models/admin/validated_leave.dart';
import '../../models/admin/validated_mission.dart';
import '../../models/request_item.dart';
import '../../services/validated_request_service.dart';
import '../../utils/format_utils.dart';
import '../../widgets/admin/request_filter_bar.dart';
import '../../widgets/admin/request_info_card.dart';
import '../../widgets/agent/status_badge.dart';

class AdminRequestsScreen extends StatefulWidget {
  const AdminRequestsScreen({super.key});

  @override
  State<AdminRequestsScreen> createState() => _AdminRequestsScreenState();
}

class _AdminRequestsScreenState extends State<AdminRequestsScreen> {
  late int _month; // 1 à 12
  late int _year; // ex : 2026
  RequestKind _kind = RequestKind.conge;

  @override
  void initState() {
    super.initState();
    // Au départ : le mois et l'année d'aujourd'hui.
    final now = DateTime.now();
    _month = now.month;
    _year = now.year;
    AdminRequestService.revision.addListener(_updated);
  }

  void _updated() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    AdminRequestService.revision.removeListener(_updated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLeave = _kind == RequestKind.conge;

    // On ne charge que la liste de la partie affichée.
    final List<AdminLeave> leaves = isLeave
        ? AdminRequestService.leaves(month: _month, year: _year)
        : [];
    final List<AdminMission> missions = isLeave
        ? []
        : AdminRequestService.missions(month: _month, year: _year);
    final count = isLeave ? leaves.length : missions.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        Text(
          'Liste des demandes',
          style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        RequestFilterBar(
          month: _month,
          year: _year,
          kind: _kind,
          onMonthChanged: (m) => setState(() => _month = m),
          onYearChanged: (y) => setState(() => _year = y),
          onKindChanged: (k) => setState(() => _kind = k),
        ),
        const SizedBox(height: 14),
        Text(
          count == 1 ? '1 demande' : '$count demandes',
          style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 8),

        if (count == 0)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Center(
              child: Text(
                'Aucune demande pour cette période',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
          )
        else if (isLeave)
          // ---------- Les congés ----------
          for (final l in leaves)
            RequestInfoCard(
              nom: l.nom,
              matricule: l.matricule,
              // En haut à droite : le statut (en attente, validée, refusée).
              trailing: StatusBadge(status: l.status),
              lines: {
                'Service': l.service,
                'Division': l.division,
                'Type de congé': l.type,
                'De': formatDate(l.dateDebut),
                'Au': formatDate(l.dateFin),
                'Jours': '${l.jours}',
                if (l.motifRefus != null) 'Motif du refus': l.motifRefus!,
              },
            )
        else
          // ---------- Les missions ----------
          for (final m in missions)
            RequestInfoCard(
              nom: m.nom,
              matricule: m.matricule,
              trailing: StatusBadge(status: m.status),
              lines: {
                'Service': m.service,
                'Division': m.division,
                'Ville de départ': m.villeDepart,
                'Ville de destination': m.villeDestination,
                'Date aller': formatDate(m.dateAller),
                'Date de retour': formatDate(m.dateRetour),
                'Type de transport': m.transport,
                'Voiture de service': m.voiture ?? '—',
                if (m.affectation != null) 'Traitement SMC': m.affectation!,
                if (m.motifRefus != null) 'Motif du refus': m.motifRefus!,
              },
            ),
      ],
    );
  }
}