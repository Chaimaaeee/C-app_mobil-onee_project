import '/utils/manager_format.dart';
import 'manager_request_status.dart';

// Modèle : une demande de congé reçue par le responsable.
class ManagerLeaveRequest {
  final int id;
  // L'agent
  final String agentName;
  final String matricule;
  final String grade;
  final String service;
  final String division;
  final String situation;
  final DateTime dateDemande;
  // Le congé
  final String typeConge; // ex : annuel, maladie, exceptionnel
  final DateTime dateDebut;
  final DateTime dateFin;
  final String? remplacant;
  final String? telephone;
  final String? adresse;
  final num soldeDisponible; // en jours
  final String motif;
  // La décision (modifiables : le service les change puis prévient l'écran)
  ManagerRequestStatus status;
  String? motifRefus;
  final String suiviGlobal;

  ManagerLeaveRequest({
    required this.id,
    required this.agentName,
    required this.matricule,
    required this.grade,
    required this.service,
    required this.division,
    required this.situation,
    required this.dateDemande,
    required this.typeConge,
    required this.dateDebut,
    required this.dateFin,
    this.remplacant,
    this.telephone,
    this.adresse,
    required this.soldeDisponible,
    required this.motif,
    this.status = ManagerRequestStatus.enAttente,
    this.motifRefus,
    this.suiviGlobal = 'En attente',
  });

  // Calculés : ils ne peuvent plus contredire le nom ou les dates.
  String get initials => initialsOf(agentName);
  int get nombreJours => dateFin.difference(dateDebut).inDays + 1;
}
