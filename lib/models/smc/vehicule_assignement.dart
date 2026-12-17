// Modèle : l'affectation d'un véhicule à une mission.
// Le matricule et la marque du véhicule sont recopiés : l'historique reste
// lisible même si le véhicule est modifié ou supprimé plus tard.
class VehicleAssignment {
  final int id;
  final int missionId;
  final String agentName;
  final int vehicleId;
  final String vehicleMatricule;
  final String vehicleMarque;
  final String objet; // objet de la mission
  final DateTime dateAller;
  final DateTime dateRetour;
  final bool combined; // true : mission combinée avec d'autres

  const VehicleAssignment({
    required this.id,
    required this.missionId,
    required this.agentName,
    required this.vehicleId,
    required this.vehicleMatricule,
    required this.vehicleMarque,
    required this.objet,
    required this.dateAller,
    required this.dateRetour,
    this.combined = false,
  });
}