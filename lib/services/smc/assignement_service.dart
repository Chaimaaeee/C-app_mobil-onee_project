import 'package:flutter/foundation.dart';

import '../../models/smc/smc_mission_request.dart';
import '../../models/smc/vehicule.dart';
import '../../models/smc/vehicule_assignement.dart';
import 'vehicule_service.dart';

// Service des AFFECTATIONS : la liste des véhicules assignés aux missions,
// et le calcul des véhicules disponibles sur une période.
// Il utilise VehicleService (pour connaître les véhicules).
class AssignmentService extends ChangeNotifier {
  AssignmentService._();
  static final AssignmentService instance = AssignmentService._();

  int _prochainId = 100;

  final List<VehicleAssignment> _assignments = [
    VehicleAssignment(
      id: 1,
      missionId: 4,
      agentName: 'Fatima Bourigue',
      vehicleId: 1,
      vehicleMatricule: '35690 - 6 - ب',
      vehicleMarque: 'Renault',
      objet: 'Visite de suivi',
      dateAller: DateTime(2026, 7, 13),
      dateRetour: DateTime(2026, 7, 16),
    ),
  ];

  // ---------- Lecture ----------

  List<VehicleAssignment> get assignments => List.unmodifiable(_assignments);

  // La liste des affectations, des plus récentes aux plus anciennes.
  List<VehicleAssignment> get assignmentsSorted {
    final liste = [..._assignments];
    liste.sort((a, b) => b.dateAller.compareTo(a.dateAller));
    return liste;
  }

  // ---------- Véhicules disponibles ----------

  // Un véhicule est disponible s'il n'est affecté à aucune mission
  // qui chevauche la période [aller, retour].
  List<Vehicle> availableVehicles(DateTime aller, DateTime retour) {
    return VehicleService.instance.vehicles.where((v) {
      final occupe = _assignments.any((a) =>
          a.vehicleId == v.id &&
          !a.dateAller.isAfter(retour) &&
          !a.dateRetour.isBefore(aller));
      return !occupe;
    }).toList();
  }

  // ---------- Création (appelée par le service des demandes) ----------

  // Une affectation par mission. Pour une mission combinée, toutes les
  // missions partagent le même véhicule et les mêmes dates.
  void createFor(
    List<SmcMissionRequest> missions,
    Vehicle vehicle,
    DateTime aller,
    DateTime retour,
    bool combined,
  ) {
    for (final m in missions) {
      _assignments.add(VehicleAssignment(
        id: _prochainId++,
        missionId: m.id,
        agentName: m.agentName,
        vehicleId: vehicle.id,
        vehicleMatricule: vehicle.matricule,
        vehicleMarque: vehicle.marque,
        objet: m.objet,
        dateAller: aller,
        dateRetour: retour,
        combined: combined,
      ));
    }
    notifyListeners();
  }
}