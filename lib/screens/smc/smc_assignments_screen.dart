import 'package:flutter/material.dart';
import '../../models/smc/smc_mission_request.dart';
import '../../services/smc/mission_request_service.dart';
import '../../utils/manager_format.dart';
import '../../widgets/smc/Demandes mission/mission_detail_sheet.dart';
import '../../widgets/smc/Demandes mission/mission_status_pill.dart';
import '../../widgets/smc/Demandes mission/smc_filter_bar.dart';

class SmcAssignmentsScreen extends StatefulWidget {
  const SmcAssignmentsScreen({super.key});
  @override
  State<SmcAssignmentsScreen> createState() => _SmcAssignmentsScreenState();
}

class _SmcAssignmentsScreenState extends State<SmcAssignmentsScreen> {
  SmcMissionFilter _filter = SmcMissionFilter.toutes;

  @override
  Widget build(BuildContext context) {
    final service = MissionRequestService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final missions = service.missionsFor(_filter);
        final groups = <String, List<SmcMissionRequest>>{};
        for (final m in missions) {
          groups.putIfAbsent(m.groupeId ?? 'mission-${m.id}', () => []).add(m);
        }
        return RefreshIndicator(
          onRefresh: () async {
            try {
              await service.refresh();
            } catch (e) {
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              SmcFilterBar<SmcMissionFilter>(
                values: SmcMissionFilter.values,
                labelOf: (f) => f.label,
                selected: _filter,
                onSelected: (f) => setState(() => _filter = f),
              ),
              const SizedBox(height: 12),
              if (groups.isEmpty)
                const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Aucune mission pour ce filtre'))),
              for (final group in groups.values)
                _AssignmentGroup(missions: group),
            ],
          ),
        );
      },
    );
  }
}

class _AssignmentGroup extends StatelessWidget {
  final List<SmcMissionRequest> missions;
  const _AssignmentGroup({required this.missions});

  @override
  Widget build(BuildContext context) {
    final first = missions.first;
    final grouped = first.groupeId != null;
    final start = first.affectationDebut ?? first.dateAller;
    final end = first.affectationFin ?? first.dateRetour;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(grouped ? 'Mission regroupée · ${missions.length} demandes' : first.objet,
                style: const TextStyle(fontWeight: FontWeight.bold))),
              MissionStatusPill(status: first.status),
            ]),
            const SizedBox(height: 8),
            Text(first.trajet),
            Text('${fmtDate(start)} → ${fmtDate(end)}'),
            if (first.vehicleLabel != null) Text('Véhicule : ${first.vehicleLabel}'),
            if (first.motifRefus != null) Text('Motif du refus : ${first.motifRefus}',
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
            const Divider(),
            for (final m in missions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(m.agentName),
                subtitle: Text('${m.matricule} · ${m.objet}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showMissionDetail(context, m),
              ),
          ],
        ),
      ),
    );
  }
}
