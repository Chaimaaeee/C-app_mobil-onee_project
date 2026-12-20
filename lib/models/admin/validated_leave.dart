import '../request_item.dart'; // pour RequestStatus (en attente, validée, refusée)

// Modèle : un congé, tel que l'administrateur le consulte
// (matricule, nom, service, division, type de congé, de, au, jours, statut).
class AdminLeave {
  final String matricule;
  final String nom;
  final String service;
  final String division;
  final String type; // Annuel, Maladie, Exceptionnel
  final DateTime dateDebut;
  final DateTime dateFin;
  final RequestStatus status;
  final String? motifRefus;

  const AdminLeave({
    required this.matricule,
    required this.nom,
    required this.service,
    required this.division,
    required this.type,
    required this.dateDebut,
    required this.dateFin,
    required this.status,
    this.motifRefus,
  });

  // Nombre de jours (début et fin inclus).
  int get jours => dateFin.difference(dateDebut).inDays + 1;
}