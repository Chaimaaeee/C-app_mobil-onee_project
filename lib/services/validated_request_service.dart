import '../models/admin/validated_mission.dart';
import '../models/admin/validated_leave.dart';
import '../models/request_item.dart';

// Service : les demandes (congés et missions) que l'administrateur consulte,
// avec leur statut (en attente, validée, refusée).
// Pour l'instant : des données de test en mémoire.
// Plus tard : ce fichier demandera au serveur les demandes d'un mois / d'une année.
class AdminRequestService {
  static final List<AdminLeave> _leaves = [
    // ---- Juillet 2026 (comme sur la page web) ----
    AdminLeave(
      matricule: '2016', nom: 'Amine Chin',
      service: 'Service Maintenance', division: 'Division Industrielle',
      type: 'Exceptionnel', status: RequestStatus.validee,
      dateDebut: DateTime(2026, 7, 20), dateFin: DateTime(2026, 7, 22),
    ),
    AdminLeave(
      matricule: '986527', nom: 'Aymen Zahiri',
      service: 'Service Maintenance', division: 'Division Industrielle',
      type: 'Annuel', status: RequestStatus.validee,
      dateDebut: DateTime(2026, 7, 13), dateFin: DateTime(2026, 7, 17),
    ),
    AdminLeave(
      matricule: '87654', nom: 'Fatima Bourigue',
      service: 'Service Maintenance', division: 'Division Industrielle',
      type: 'Maladie', status: RequestStatus.validee,
      dateDebut: DateTime(2026, 7, 13), dateFin: DateTime(2026, 7, 17),
    ),
    AdminLeave(
      matricule: '2017', nom: 'Mouad El Jouhari',
      service: 'Service Maintenance', division: 'Division Industrielle',
      type: 'Annuel', status: RequestStatus.validee,
      dateDebut: DateTime(2026, 7, 9), dateFin: DateTime(2026, 7, 10),
    ),
    AdminLeave(
      matricule: '459876', nom: 'Hicham Amraoui',
      service: 'Services RH', division: 'Division Ressources',
      type: 'Exceptionnel', status: RequestStatus.validee,
      dateDebut: DateTime(2026, 7, 7), dateFin: DateTime(2026, 7, 9),
    ),
    AdminLeave(
      matricule: '2012', nom: 'Faida Zahira',
      service: 'Services RH', division: 'Division Ressources',
      type: 'Maladie', status: RequestStatus.validee,
      dateDebut: DateTime(2026, 7, 6), dateFin: DateTime(2026, 7, 9),
    ),
    AdminLeave(
      matricule: '2017', nom: 'Mouad El Jouhari',
      service: 'Service Maintenance', division: 'Division Industrielle',
      type: 'Annuel', status: RequestStatus.validee,
      dateDebut: DateTime(2026, 7, 1), dateFin: DateTime(2026, 7, 3),
    ),
    // ---- Juillet 2026 : une demande en attente et une refusée ----
    AdminLeave(
      matricule: '2016', nom: 'Amine Chin',
      service: 'Service Maintenance', division: 'Division Industrielle',
      type: 'Annuel', status: RequestStatus.enAttente,
      dateDebut: DateTime(2026, 7, 27), dateFin: DateTime(2026, 7, 31),
    ),
    AdminLeave(
      matricule: '986527', nom: 'Aymen Zahiri',
      service: 'Service Maintenance', division: 'Division Industrielle',
      type: 'Exceptionnel', status: RequestStatus.refusee,
      dateDebut: DateTime(2026, 7, 23), dateFin: DateTime(2026, 7, 24),
    ),
    // ---- Juillet 2025 ----
    AdminLeave(
      matricule: '2012', nom: 'Faida Zahira',
      service: 'Services RH', division: 'Division Ressources',
      type: 'Annuel', status: RequestStatus.validee,
      dateDebut: DateTime(2025, 7, 14), dateFin: DateTime(2025, 7, 18),
    ),
    // ---- Novembre 2026 ----
    AdminLeave(
      matricule: '2012', nom: 'Faida Zahira',
      service: 'Services RH', division: 'Division Ressources',
      type: 'Annuel', status: RequestStatus.validee,
      dateDebut: DateTime(2026, 11, 9), dateFin: DateTime(2026, 11, 13),
    ),
    // ---- Décembre 2026 ----
    AdminLeave(
      matricule: '247643', nom: 'Ali Abidi',
      service: 'Services RH', division: 'Division Ressources',
      type: 'Annuel', status: RequestStatus.validee,
      dateDebut: DateTime(2026, 12, 14), dateFin: DateTime(2026, 12, 18),
    ),
    AdminLeave(
      matricule: '986527', nom: 'Aymen Zahiri',
      service: 'Service Maintenance', division: 'Division Industrielle',
      type: 'Maladie', status: RequestStatus.validee,
      dateDebut: DateTime(2026, 12, 1), dateFin: DateTime(2026, 12, 3),
    ),
    AdminLeave(
      matricule: '2031', nom: 'Zineb Berrada',
      service: 'Services RH', division: 'Division Ressources',
      type: 'Exceptionnel', status: RequestStatus.enAttente,
      dateDebut: DateTime(2026, 12, 21), dateFin: DateTime(2026, 12, 22),
    ),
    AdminLeave(
      matricule: '2016', nom: 'Amine Chin',
      service: 'Service Maintenance', division: 'Division Industrielle',
      type: 'Maladie', status: RequestStatus.refusee,
      dateDebut: DateTime(2026, 12, 15), dateFin: DateTime(2026, 12, 16),
    ),
    // ---- Janvier 2027 (pour tester l'année suivante) ----
    AdminLeave(
      matricule: '247643', nom: 'Ali Abidi',
      service: 'Services RH', division: 'Division Ressources',
      type: 'Annuel', status: RequestStatus.enAttente,
      dateDebut: DateTime(2027, 1, 12), dateFin: DateTime(2027, 1, 16),
    ),
  ];

  static final List<AdminMission> _missions = [
    // ---- Juillet 2026 (comme sur la page web) ----
    AdminMission(
      matricule: '87654', nom: 'Fatima Bourigue',
      service: 'Service Maintenance', division: 'Division Industrielle',
      villeDepart: 'Nador', villeDestination: 'Casablanca',
      dateAller: DateTime(2026, 7, 13), dateRetour: DateTime(2026, 7, 16),
      transport: 'Voiture service', voiture: '35690 - 6 - ب — Renault',
      status: RequestStatus.validee,
    ),
    AdminMission(
      matricule: '247643', nom: 'Ali Abidi',
      service: 'Services RH', division: 'Division Ressources',
      villeDepart: 'Nador', villeDestination: 'Errachidia',
      dateAller: DateTime(2026, 7, 7), dateRetour: DateTime(2026, 7, 8),
      transport: 'Voiture service', voiture: '78124-48 — Dacia',
      status: RequestStatus.validee,
    ),
    AdminMission(
      matricule: '986527', nom: 'Aymen Zahiri',
      service: 'Service Maintenance', division: 'Division Industrielle',
      villeDepart: 'Nador', villeDestination: 'Errachidia',
      dateAller: DateTime(2026, 7, 7), dateRetour: DateTime(2026, 7, 8),
      transport: 'Voiture service', voiture: '78124-48 — Dacia',
      status: RequestStatus.validee,
    ),
    // ---- Juillet 2025 ----
    AdminMission(
      matricule: '986527', nom: 'Aymen Zahiri',
      service: 'Service Maintenance', division: 'Division Industrielle',
      villeDepart: 'Nador', villeDestination: 'Oujda',
      dateAller: DateTime(2025, 7, 8), dateRetour: DateTime(2025, 7, 9),
      transport: 'Voiture service', voiture: '78124-48 — Dacia',
      status: RequestStatus.validee,
    ),
    // ---- Novembre 2026 ----
    AdminMission(
      matricule: '986527', nom: 'Aymen Zahiri',
      service: 'Service Maintenance', division: 'Division Industrielle',
      villeDepart: 'Nador', villeDestination: 'Fès',
      dateAller: DateTime(2026, 11, 5), dateRetour: DateTime(2026, 11, 6),
      transport: 'Véhicule personnel',
      status: RequestStatus.validee,
    ),
    // ---- Décembre 2026 ----
    AdminMission(
      matricule: '247643', nom: 'Ali Abidi',
      service: 'Services RH', division: 'Division Ressources',
      villeDepart: 'Nador', villeDestination: 'Errachidia',
      dateAller: DateTime(2026, 12, 3), dateRetour: DateTime(2026, 12, 4),
      transport: 'Voiture service', voiture: '78124-48 — Dacia',
      status: RequestStatus.validee,
    ),
    AdminMission(
      matricule: '2016', nom: 'Amine Chin',
      service: 'Service Maintenance', division: 'Division Industrielle',
      villeDepart: 'Nador', villeDestination: 'Fès',
      dateAller: DateTime(2026, 12, 10), dateRetour: DateTime(2026, 12, 11),
      transport: 'Véhicule personnel',
      status: RequestStatus.validee,
    ),
    AdminMission(
      matricule: '1963', nom: 'Alaoui Mustapha',
      service: '—', division: 'Division Ressources',
      villeDepart: 'Errachidia', villeDestination: 'Nador',
      dateAller: DateTime(2026, 12, 8), dateRetour: DateTime(2026, 12, 9),
      transport: 'Véhicule personnel',
      status: RequestStatus.enAttente,
    ),
    AdminMission(
      matricule: '2031', nom: 'Zineb Berrada',
      service: 'Services RH', division: 'Division Ressources',
      villeDepart: 'Nador', villeDestination: 'Oujda',
      dateAller: DateTime(2026, 12, 15), dateRetour: DateTime(2026, 12, 16),
      transport: 'Voiture service',
      status: RequestStatus.refusee,
    ),
  ];

  // Les congés d'un mois (1 à 12) et d'une année.
  // Les plus récents d'abord, comme sur la page web.
  static List<AdminLeave> leaves({required int month, required int year}) {
    final list = _leaves
        .where((l) => l.dateDebut.month == month && l.dateDebut.year == year)
        .toList();
    list.sort((a, b) => b.dateDebut.compareTo(a.dateDebut));
    return list;
  }

  // Les missions d'un mois (1 à 12) et d'une année.
  static List<AdminMission> missions({required int month, required int year}) {
    final list = _missions
        .where((m) => m.dateAller.month == month && m.dateAller.year == year)
        .toList();
    list.sort((a, b) => b.dateAller.compareTo(a.dateAller));
    return list;
  }
}