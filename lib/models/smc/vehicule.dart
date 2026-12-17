// Situation d'un véhicule.
enum VehicleStatus { disponible, enMission, maintenance }

extension VehicleStatusText on VehicleStatus {
  String get label => this == VehicleStatus.disponible
      ? 'Disponible'
      : this == VehicleStatus.maintenance
      ? 'En maintenance'
      : 'En mission';
}

// Modèle : un véhicule du parc automobile.
class Vehicle {
  final int id;
  final String matricule; // ex : "78124-48"
  final String marque; // ex : "Dacia"
  final String modele; // ex : "Dokker" (peut être vide)
  final VehicleStatus situation;

  const Vehicle({
    required this.id,
    required this.matricule,
    required this.marque,
    this.modele = '',
    this.situation = VehicleStatus.disponible,
  });

  // "Dacia Dokker"
  String get marqueModele => modele.isEmpty ? marque : '$marque $modele';

  // Copie du véhicule avec quelques champs changés.
  Vehicle copyWith({
    String? matricule,
    String? marque,
    String? modele,
    VehicleStatus? situation,
  }) {
    return Vehicle(
      id: id,
      matricule: matricule ?? this.matricule,
      marque: marque ?? this.marque,
      modele: modele ?? this.modele,
      situation: situation ?? this.situation,
    );
  }
}
