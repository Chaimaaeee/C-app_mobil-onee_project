import '../request_item.dart'; // pour RequestStatus (en attente, validée, refusée)

// Modèle : une mission, telle que l'administrateur la consulte
// (matricule, nom, service, division, villes, dates, transport, voiture, statut).
class AdminMission {
  final String matricule;
  final String nom;
  final String service;
  final String division;
  final String villeDepart;
  final String villeDestination;
  final DateTime dateAller;
  final DateTime dateRetour;
  final String transport; // ex : "Voiture service"
  final String? voiture; // ex : "78124-48 — Dacia" (null = pas de voiture)
  final RequestStatus status;
  final String? affectation;
  final String? motifRefus;

  const AdminMission({
    required this.matricule,
    required this.nom,
    required this.service,
    required this.division,
    required this.villeDepart,
    required this.villeDestination,
    required this.dateAller,
    required this.dateRetour,
    required this.transport,
    this.voiture,
    this.affectation,
    this.motifRefus,
    required this.status,
  });
}