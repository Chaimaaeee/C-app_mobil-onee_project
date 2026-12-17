import 'package:flutter/foundation.dart';

import '../../models/smc/smc_mission_request.dart';
import 'assignement_service.dart';
import 'vehicule_service.dart';

// Service des DEMANDES DE MISSION : les missions à traiter, le filtre,
// les missions combinables, l'affectation (personnelle ou combinée) et le refus.
// Quand une mission est affectée, il demande au service des affectations
// d'enregistrer l'affectation et au service des véhicules de passer le
// véhicule "En mission".
class MissionRequestService extends ChangeNotifier {
  MissionRequestService._();
  static final MissionRequestService instance = MissionRequestService._();

  final List<SmcMissionRequest> _missions = [
    SmcMissionRequest(
      id: 1,
      agentName: 'Aymen Zahiri',
      matricule: '986527',
      objet: 'Réunion de coordination',
      trajet: 'Errachidia',
      dateAller: DateTime(2026, 7, 7),
      dateRetour: DateTime(2026, 7, 8),
      observations:
          'Participer à une réunion de planification visant à organiser les travaux de maintenance préventive, à définir le calendrier des interventions et à coordonner les équipes techniques.',
    ),
    SmcMissionRequest(
      id: 2,
      agentName: 'Ali Abidi',
      matricule: '347643',
      objet: 'Mission de représentation',
      trajet: 'Errachidia',
      dateAller: DateTime(2026, 7, 7),
      dateRetour: DateTime(2026, 7, 8),
      observations:
          "Représentation de la direction lors d'une réunion, d'une conférence ou d'un événement officiel.",
    ),
    SmcMissionRequest(
      id: 3,
      agentName: 'Hicham Amraoui',
      matricule: '247678',
      objet: 'Mission de contrôle',
      trajet: 'Fès – Errachidia',
      dateAller: DateTime(2026, 7, 20),
      dateRetour: DateTime(2026, 7, 21),
      observations: 'Contrôle des installations de la station de pompage.',
    ),
    SmcMissionRequest(
      id: 4,
      agentName: 'Fatima Bourigue',
      matricule: '412908',
      objet: 'Visite de suivi',
      trajet: 'Goulmima',
      dateAller: DateTime(2026, 7, 13),
      dateRetour: DateTime(2026, 7, 16),
      observations: 'Visite de suivi des chantiers en cours.',
      status: SmcMissionStatus.affectee,
    ),
  ];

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
        .where((m) =>
            m.id != mission.id &&
            m.status == SmcMissionStatus.enAttente &&
            m.trajet.trim().toLowerCase() == trajet)
        .toList();
  }

  bool isCombinable(SmcMissionRequest mission) =>
      mission.status == SmcMissionStatus.enAttente &&
      combinableWith(mission).isNotEmpty;

  // ---------- Affectation personnelle ----------

  // Renvoie un message d'erreur, ou null si l'affectation est enregistrée.
  String? assignPersonal(SmcMissionRequest mission, int? vehicleId) {
    final vehicle = VehicleService.instance.byId(vehicleId);
    if (vehicle == null) return 'Veuillez sélectionner un véhicule.';

    _assign([mission], vehicle.id, mission.dateAller, mission.dateRetour, false);
    return null;
  }

  // ---------- Affectation combinée ----------

  // [others] : les autres missions cochées. Les dates sont celles du groupe.
  String? assignCombined({
    required SmcMissionRequest main,
    required List<SmcMissionRequest> others,
    required DateTime? aller,
    required DateTime? retour,
    required int? vehicleId,
  }) {
    if (aller == null) return "La date d'aller est obligatoire.";
    if (retour == null) return 'La date de retour est obligatoire.';
    if (retour.isBefore(aller)) {
      return "La date de retour doit être après la date d'aller.";
    }
    final vehicle = VehicleService.instance.byId(vehicleId);
    if (vehicle == null) return 'Veuillez sélectionner un véhicule.';

    _assign([main, ...others], vehicle.id, aller, retour, true);
    return null;
  }

  // ---------- Refus (aucun véhicule disponible) : le motif est obligatoire ----------

  String? refuse(List<SmcMissionRequest> missions, String motif) {
    if (motif.trim().isEmpty) return 'Le motif du refus est obligatoire.';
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
  void _assign(
    List<SmcMissionRequest> missions,
    int vehicleId,
    DateTime aller,
    DateTime retour,
    bool combined,
  ) {
    final vehicle = VehicleService.instance.byId(vehicleId);
    if (vehicle == null) return;

    AssignmentService.instance.createFor(missions, vehicle, aller, retour, combined);
    for (final m in missions) {
      _replace(m.copyWith(status: SmcMissionStatus.affectee));
    }
    VehicleService.instance.markInMission(vehicle.id);
    notifyListeners();
  }
}