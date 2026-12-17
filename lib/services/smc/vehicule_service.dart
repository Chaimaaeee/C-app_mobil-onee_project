import 'package:flutter/foundation.dart';

import '../../models/smc/vehicule.dart';

import '../api.dart';

class VehicleService extends ChangeNotifier {
  VehicleService._();
  static final VehicleService instance = VehicleService._();

  final _vehicles = <Vehicle>[];
  void clear() {
    _vehicles.clear();
    notifyListeners();
  }

  Vehicle parse(Map<String, dynamic> row) => Vehicle(
    id: row['id'],
    matricule: row['matricule'],
    marque: row['marque'],
    modele: row['modele'] ?? '',
    situation: switch (row['statut']) {
      'disponible' => VehicleStatus.disponible,
      'en_mission' => VehicleStatus.enMission,
      _ => VehicleStatus.maintenance,
    },
  );
  Future<void> refresh() async {
    final rows = await Api.list('/smc/parc');
    _vehicles
      ..clear()
      ..addAll(rows.map(parse));
    notifyListeners();
  }
  // ---------- Lecture ----------

  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);

  Vehicle? byId(int? id) {
    if (id == null) return null;
    for (final v in _vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  // Les deux statistiques de la page.
  int get totalVehicles => _vehicles.length;
  int get vehiclesInMission =>
      _vehicles.where((v) => v.situation == VehicleStatus.enMission).length;

  // Recherche par matricule, marque ou modèle (texte vide = tous).
  List<Vehicle> searchVehicles(String texte) {
    final q = texte.trim().toLowerCase();
    if (q.isEmpty) return vehicles;
    return _vehicles.where((v) {
      return v.matricule.toLowerCase().contains(q) ||
          v.marque.toLowerCase().contains(q) ||
          v.modele.toLowerCase().contains(q);
    }).toList();
  }

  // ---------- Règles de validation du formulaire ----------

  String? validateMatricule(String? valeur, {int? excludeId}) {
    final v = (valeur ?? '').trim();
    if (v.isEmpty) return 'Le matricule est obligatoire.';
    final doublon = _vehicles.any(
      (x) => x.id != excludeId && x.matricule.toLowerCase() == v.toLowerCase(),
    );
    if (doublon) return 'Ce matricule existe déjà.';
    return null;
  }

  String? validateMarque(String? valeur) {
    if ((valeur ?? '').trim().isEmpty) return 'La marque est obligatoire.';
    return null;
  }

  // ---------- Ajouter, modifier, supprimer ----------

  Future<void> save(
    Vehicle? vehicle, {
    required String matricule,
    required String marque,
    required String modele,
    required VehicleStatus situation,
  }) async {
    final result = await Api.call(
      vehicle == null ? '/smc/parc' : '/smc/parc/${vehicle.id}',
      method: vehicle == null ? 'POST' : 'PUT',
      body: {
        'matricule': matricule.trim(),
        'marque': marque.trim(),
        'modele': modele.trim(),
        'statut': switch (situation) {
          VehicleStatus.disponible => 'disponible',
          VehicleStatus.enMission => 'en_mission',
          VehicleStatus.maintenance => 'en_maintenance',
        },
      },
    );
    final saved = parse(result['data']);
    _vehicles.removeWhere((v) => v.id == saved.id);
    _vehicles.add(saved);
    notifyListeners();
  }

  // Renvoie un message d'erreur, ou null si le véhicule est supprimé.
  Future<String?> deleteVehicle(Vehicle vehicle) async {
    if (vehicle.situation == VehicleStatus.enMission) {
      return 'Impossible : ce véhicule est actuellement en mission.';
    }
    try {
      await Api.call("/smc/parc/${vehicle.id}", method: "DELETE");
    } catch (e) {
      return e.toString();
    }
    _vehicles.removeWhere((v) => v.id == vehicle.id);
    notifyListeners();
    return null;
  }

  // ---------- Appelé par le service des demandes après une affectation ----------

  // Le système met à jour la disponibilité du véhicule.
  void markInMission(int id) {
    final i = _vehicles.indexWhere((v) => v.id == id);
    if (i == -1) return;
    _vehicles[i] = _vehicles[i].copyWith(situation: VehicleStatus.enMission);
    notifyListeners();
  }
}
