import '/utils/manager_format.dart';
import 'manager_request_status.dart';

// Modèle : une demande de mission reçue par le responsable.
class ManagerMissionRequest {
  final int id;
  // L'agent
  final String agentName;
  final String matricule;
  final String grade;
  final String service;
  final String division;
  final String situation;
  final DateTime dateDemande;
  // La mission
  final String objet; // ex : Réunion de coordination
  final String trajet; // ex : Fès – Errachidia
  final DateTime dateAller;
  final DateTime dateRetour;
  final String transport; // ex : Véhicule de service
  final String observations;
  // La décision (modifiables : le service les change puis prévient l'écran)
  ManagerRequestStatus status;
  String? motifRefus;
  final String suiviGlobal;

  ManagerMissionRequest({
    required this.id,
    required this.agentName,
    required this.matricule,
    required this.grade,
    required this.service,
    required this.division,
    required this.situation,
    required this.dateDemande,
    required this.objet,
    required this.trajet,
    required this.dateAller,
    required this.dateRetour,
    required this.transport,
    required this.observations,
    this.status = ManagerRequestStatus.enAttente,
    this.motifRefus,
    this.suiviGlobal = 'En attente',
  });

  String get initials => initialsOf(agentName);
}