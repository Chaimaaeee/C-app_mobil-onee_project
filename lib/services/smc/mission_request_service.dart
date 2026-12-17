import 'package:flutter/foundation.dart';

import '../../models/smc/smc_mission_request.dart';
import 'assignement_service.dart';
import 'vehicule_service.dart';
import '../api.dart';

// Service des DEMANDES DE MISSION : les missions à traiter, le filtre,
// les missions combinables, l'affectation (personnelle ou combinée) et le refus.
// Quand une mission est affectée, il demande au service des affectations
// d'enregistrer l'affectation et au service des véhicules de passer le
// véhicule "En mission".
class MissionRequestService extends ChangeNotifier {
  MissionRequestService._();
  static final MissionRequestService instance = MissionRequestService._();

  final _missions = <SmcMissionRequest>[];
  void clear() {
    _missions.clear();
    AssignmentService.instance.clear();
    VehicleService.instance.clear();
    notifyListeners();
  }

  Future<void> refresh() async {
    await VehicleService.instance.refresh();
    final rows = await Api.list('/smc/suivi');
    _missions.clear();
    AssignmentService.instance.clear();
    for (final r in rows) {
      final a = r['demande']['agent'];
      final m = SmcMissionRequest(
        id: r['id'],
        agentName: "${a['prenom']} ${a['nom']}",
        matricule: a['matricule'],
        objet: r['objet_mission'],
        trajet: "${r['ville_depart']} → ${r['ville_destination']}",
        dateAller: Api.day(r['date_aller']),
        dateRetour: Api.day(r['date_retour'] ?? r['date_aller']),
        observations: r['observations'] ?? '',
        motifRefus: r['motif_affectation'],
        status: switch (r['statut_affectation']) {
          'affectee' => SmcMissionStatus.affectee,
          'refusee' => SmcMissionStatus.refusee,
          _ => SmcMissionStatus.enAttente,
        },
      );
      _missions.add(m);
      final v = VehicleService.instance.byId(r['vehicule_id']);
      if (v != null) {
        AssignmentService.instance.createFor(
          [m],
          v,
          Api.day(r['affectation_debut'] ?? r['date_aller']),
          Api.day(r['affectation_fin'] ?? r['date_retour'] ?? r['date_aller']),
          r['groupe'] == true || r['groupe'] == 1,
        );
      }
    }
    notifyListeners();
  }
  // ---------- Lecture ----------

  // Missions affichées avec le filtre choisi (Toutes, En attente, Affectées).
  List<SmcMissionRequest> missionsFor(SmcMissionFilter filtre) =>
      _missions.where((m) => filtre.accepts(m.status)).toList();

  // Nombre affiché sur la barre du bas.
  int get pendingMissionsCount =>
      _missions.where((m) => m.status == SmcMissionStatus.enAttente).length;

  // ---------- Missions combinables ----------

  // Les AUTRES missions en attente qui ont le même trajet.
  List<SmcMissionRequest> combinableWith(SmcMissionRequest mission) {
    final trajet = mission.trajet.trim().toLowerCase();
    return _missions
        .where(
          (m) =>
              m.id != mission.id &&
              m.status == SmcMissionStatus.enAttente &&
              m.trajet.trim().toLowerCase() == trajet,
        )
        .toList();
  }

  bool isCombinable(SmcMissionRequest mission) =>
      mission.status == SmcMissionStatus.enAttente &&
      combinableWith(mission).isNotEmpty;

  // ---------- Affectation personnelle ----------

  // Renvoie un message d'erreur, ou null si l'affectation est enregistrée.
  Future<String?> assignPersonal(
    SmcMissionRequest mission,
    int? vehicleId,
  ) async {
    final vehicle = VehicleService.instance.byId(vehicleId);
    if (vehicle == null) return 'Veuillez sélectionner un véhicule.';

    return _assign(
      [mission],
      vehicle.id,
      mission.dateAller,
      mission.dateRetour,
      false,
    );
  }

  // ---------- Affectation combinée ----------

  // [others] : les autres missions cochées. Les dates sont celles du groupe.
  Future<String?> assignCombined({
    required SmcMissionRequest main,
    required List<SmcMissionRequest> others,
    required DateTime? aller,
    required DateTime? retour,
    required int? vehicleId,
  }) async {
    if (aller == null) return "La date d'aller est obligatoire.";
    if (retour == null) return 'La date de retour est obligatoire.';
    if (retour.isBefore(aller)) {
      return "La date de retour doit être après la date d'aller.";
    }
    final vehicle = VehicleService.instance.byId(vehicleId);
    if (vehicle == null) return 'Veuillez sélectionner un véhicule.';

    return _assign([main, ...others], vehicle.id, aller, retour, true);
  }

  // ---------- Refus (aucun véhicule disponible) : le motif est obligatoire ----------

  Future<String?> refuse(List<SmcMissionRequest> missions, String motif) async {
    if (motif.trim().isEmpty) return 'Le motif du refus est obligatoire.';
    try {
      await Api.call(
        '/smc/decision',
        method: 'POST',
        body: {
          'ids': missions.map((m) => m.id).toList(),
          'refus': true,
          'motif': motif.trim(),
        },
      );
    } catch (e) {
      return e.toString();
    }
    for (final m in missions) {
      _replace(
        m.copyWith(status: SmcMissionStatus.refusee, motifRefus: motif.trim()),
      );
    }
    notifyListeners();
    return null;
  }

  // ---------- Outils privés ----------

  void _replace(SmcMissionRequest m) {
    final i = _missions.indexWhere((x) => x.id == m.id);
    if (i != -1) _missions[i] = m;
  }

  // 1) enregistre les affectations, 2) passe les missions à "Affectée",
  // 3) passe le véhicule à "En mission".
  Future<String?> _assign(
    List<SmcMissionRequest> missions,
    int vehicleId,
    DateTime aller,
    DateTime retour,
    bool combined,
  ) async {
    final vehicle = VehicleService.instance.byId(vehicleId);
    if (vehicle == null) return 'Véhicule introuvable';
    try {
      await Api.call(
        '/smc/decision',
        method: 'POST',
        body: {
          'ids': missions.map((m) => m.id).toList(),
          'refus': false,
          'vehicule_id': vehicle.id,
          'aller': Api.date(aller),
          'retour': Api.date(retour),
        },
      );
    } catch (e) {
      return e.toString();
    }

    AssignmentService.instance.createFor(
      missions,
      vehicle,
      aller,
      retour,
      combined,
    );
    for (final m in missions) {
      _replace(m.copyWith(status: SmcMissionStatus.affectee));
    }
    VehicleService.instance.markInMission(vehicle.id);
    notifyListeners();
    return null;
  }
}
