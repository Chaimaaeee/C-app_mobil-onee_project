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
  int _version = 0;
  bool _processing = false;
  void clear() {
    _version++;
    _processing = false;
    _missions.clear();
    AssignmentService.instance.clear();
    VehicleService.instance.clear();
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_processing) return;
    final version = ++_version;
    await VehicleService.instance.refresh();
    final rows = await Api.list('/smc/suivi');
    if (version != _version) return;
    _missions.clear();
    AssignmentService.instance.clear();
    for (final r in rows) {
      final a = r['demande']['agent'];
      final vehicle = r['vehicule'];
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
        groupeId: r['groupe_id'],
        vehicleLabel: vehicle == null ? null : "${vehicle['matricule']} — ${vehicle['marque']}",
        affectationDebut: r['affectation_debut'] == null ? null : Api.day(r['affectation_debut']),
        affectationFin: r['affectation_fin'] == null ? null : Api.day(r['affectation_fin']),
        status: switch (r['statut_affectation']) {
          'affectee' => SmcMissionStatus.affectee,
          'refusee' => SmcMissionStatus.refusee,
          _ => SmcMissionStatus.enAttente,
        },
      );
      _missions.add(m);
      final v = VehicleService.instance.byId(r['vehicule_id']);
      if (v != null && m.status == SmcMissionStatus.affectee) {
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
    return _missions
        .where(
          (m) =>
              m.id != mission.id &&
              m.status == SmcMissionStatus.enAttente &&
              compatible(mission, m),
        )
        .toList();
  }

  static bool compatible(SmcMissionRequest a, SmcMissionRequest b) =>
      _normaliserTrajet(a.trajet) == _normaliserTrajet(b.trajet) &&
      _weekStart(a.dateAller) == _weekStart(b.dateAller);

  static String _normaliserTrajet(String trajet) =>
      trajet.split('→').map((ville) => ville.trim().toLowerCase()).join('→');

  static DateTime _weekStart(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));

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
    if (others.isEmpty) return 'Sélectionnez au moins une autre mission.';
    if (!others.every((m) => combinableWith(main).any((c) => c.id == m.id))) {
      return 'Les missions doivent avoir le même trajet et la même semaine de départ.';
    }
    if (aller == null) return "La date d'aller est obligatoire.";
    if (retour == null) return 'La date de retour est obligatoire.';
    if (retour.isBefore(aller)) {
      return "La date de retour doit être après la date d'aller.";
    }
    if ([main, ...others].any((m) => aller.isAfter(m.dateAller) || retour.isBefore(m.dateRetour))) {
      return 'Les dates doivent couvrir toutes les missions sélectionnées.';
    }
    final vehicle = VehicleService.instance.byId(vehicleId);
    if (vehicle == null) return 'Veuillez sélectionner un véhicule.';

    return _assign([main, ...others], vehicle.id, aller, retour, true);
  }

  // ---------- Refus (aucun véhicule disponible) : le motif est obligatoire ----------

  Future<String?> refuse(List<SmcMissionRequest> missions, String motif) async {
    if (motif.trim().isEmpty) return 'Le motif du refus est obligatoire.';
    if (_processing) return 'Un traitement est déjà en cours.';
    if (missions.isEmpty) return 'Sélectionnez une mission.';
    _processing = true;
    _version++;
    try {
      final result = await Api.call(
        '/smc/decision',
        method: 'POST',
        body: {
          'ids': missions.map((m) => m.id).toList(),
          'refus': true,
          'motif': motif.trim(),
        },
      );
      for (final m in missions) {
        _replace(m.copyWith(
          status: SmcMissionStatus.refusee, motifRefus: motif.trim(),
          groupeId: result['groupe_id'],
        ));
      }
      notifyListeners();
    } catch (e) {
      return e.toString();
    } finally {
      _processing = false;
    }
    try { await refresh(); } catch (_) {}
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
    if (_processing) return 'Un traitement est déjà en cours.';
    _processing = true;
    _version++;
    try {
      final result = await Api.call(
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
      AssignmentService.instance.createFor(missions, vehicle, aller, retour, combined);
      for (final m in missions) {
        _replace(m.copyWith(
          status: SmcMissionStatus.affectee,
          groupeId: result['groupe_id'],
          vehicleLabel: '${vehicle.matricule} — ${vehicle.marque}',
          affectationDebut: aller, affectationFin: retour,
        ));
      }
      VehicleService.instance.markInMission(vehicle.id);
      notifyListeners();
    } catch (e) {
      return e.toString();
    } finally {
      _processing = false;
    }
    try { await refresh(); } catch (_) {}
    return null;
  }
}
