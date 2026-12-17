import 'package:flutter/foundation.dart';

import '../../models/smc/vehicule.dart';

// Service des VÉHICULES : les données du parc automobile et leurs règles
// (recherche, statistiques, validation, ajout, modification, suppression).
// Il ne dépend d'aucun autre service.
// Données de test pour l'instant : pour brancher le back end, on ne change
// que l'intérieur de ce fichier.
class VehicleService extends ChangeNotifier {
  VehicleService._();
  static final VehicleService instance = VehicleService._();

  int _prochainId = 100;

  final List<Vehicle> _vehicles = [
    const Vehicle(
      id: 1,
      matricule: '35690 - 6 - ب',
      marque: 'Renault',
      modele: 'Talisman',
      situation: VehicleStatus.enMission,
    ),
    const Vehicle(id: 2, matricule: '78124-48', marque: 'Dacia', modele: 'Dokker'),
    const Vehicle(
      id: 3,
      matricule: '91245 - 25 - د',
      marque: 'Renault',
      modele: 'Mégane',
    ),
    const Vehicle(id: 4, matricule: 'u76526798', marque: 'Renault', modele: 'Express'),
  ];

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

  void addVehicle({
    required String matricule,
    required String marque,
    String modele = '',
    required VehicleStatus situation,
  }) {
    _vehicles.add(Vehicle(
      id: _prochainId++,
      matricule: matricule.trim(),
      marque: marque.trim(),
      modele: modele.trim(),
      situation: situation,
    ));
    notifyListeners();
  }

  void updateVehicle(
    Vehicle vehicle, {
    required String matricule,
    required String marque,
    String modele = '',
    required VehicleStatus situation,
  }) {
    final i = _vehicles.indexWhere((v) => v.id == vehicle.id);
    if (i == -1) return;
    _vehicles[i] = vehicle.copyWith(
      matricule: matricule.trim(),
      marque: marque.trim(),
      modele: modele.trim(),
      situation: situation,
    );
    notifyListeners();
  }

  // Renvoie un message d'erreur, ou null si le véhicule est supprimé.
  String? deleteVehicle(Vehicle vehicle) {
    if (vehicle.situation == VehicleStatus.enMission) {
      return 'Impossible : ce véhicule est actuellement en mission.';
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