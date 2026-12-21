import 'package:flutter/foundation.dart';
import '../models/admin/validated_mission.dart';
import '../models/admin/validated_leave.dart';
import '../models/request_item.dart';

import 'api.dart';
import 'request_service.dart';

class AdminRequestService {
  static final revision = ValueNotifier<int>(0);
  static final _leaves = <AdminLeave>[];
  static final _missions = <AdminMission>[];
  static void clear() {
    _leaves.clear();
    _missions.clear();
  }

  static Future<void> refresh() async {
    final rows = await Api.list('/admin/demandes');
    clear();
    for (final row in rows) {
      final a = row['agent'], v = row['mission']?['vehicule'];
      final item = RequestService.parse(row);
      if (item.kind == RequestKind.conge) {
        _leaves.add(
          AdminLeave(
            matricule: a['matricule'],
            nom: "${a['prenom']} ${a['nom']}",
            service: a['service']?['nom_service'] ?? '—',
            division: a['division']?['nom_division'] ?? '—',
            status: item.status,
            type: item.type!,
            motifRefus: item.motifRefus,
            dateDebut: item.dateDebut,
            dateFin: item.dateFin,
          ),
        );
      } else {
        _missions.add(
          AdminMission(
            matricule: a['matricule'],
            nom: "${a['prenom']} ${a['nom']}",
            service: a['service']?['nom_service'] ?? '—',
            division: a['division']?['nom_division'] ?? '—',
            status: item.status,
            villeDepart: item.villeDepart!,
            villeDestination: item.villeDestination!,
            dateAller: item.dateDebut,
            dateRetour: item.dateFin,
            transport: item.transport ?? '',
            affectation: item.affectation,
            motifRefus: item.motifRefus,
            voiture: v == null ? null : "${v['matricule']} — ${v['marque']}",
          ),
        );
      }
    }
    revision.value++;
  }

  // Les congés d'un mois (1 à 12) et d'une année.
  // Les plus récents d'abord, comme sur la page web.
  static List<AdminLeave> leaves({required int month, required int year}) {
    final list = _leaves
        .where((l) => l.dateDebut.month == month && l.dateDebut.year == year)
        .toList();
    list.sort((a, b) => b.dateDebut.compareTo(a.dateDebut));
    return list;
  }

  // Les missions d'un mois (1 à 12) et d'une année.
  static List<AdminMission> missions({required int month, required int year}) {
    final list = _missions
        .where((m) => m.dateAller.month == month && m.dateAller.year == year)
        .toList();
    list.sort((a, b) => b.dateAller.compareTo(a.dateAller));
    return list;
  }
}
