import 'package:flutter/foundation.dart';

import '../models/manager/manager_leave_request.dart';
import '../models/manager/manager_mission_request.dart';
import '../models/manager/manager_notification.dart';
import '../models/manager/manager_request_status.dart';

// Service : les demandes reçues par le responsable et ses notifications.
// Données de test (d'après le rapport) : on les remplacera par le back end.
// Chaque fonction qui change quelque chose appelle notifyListeners() :
// c'est ce qui met les écrans à jour.
class ManagerService extends ChangeNotifier {
  ManagerService._();
  static final ManagerService instance = ManagerService._();

  int _prochainId = 100; // pour les nouvelles notifications

  // Les notifications "nouvelles" pendant la visite de la page Notifications :
  // elles sont déjà marquées comme lues, mais restent mises en évidence
  // tant que le responsable reste sur cet onglet.
  final Set<int> _nouvelles = {};

  final List<ManagerLeaveRequest> _leaves = [
    ManagerLeaveRequest(
      id: 1,
      agentName: 'Hicham Amraoui',
      matricule: '247678',
      grade: 'Agent',
      service: 'Service Maintenance',
      division: 'Division Industrielle',
      situation: 'Titulaire',
      dateDemande: DateTime(2026, 6, 8, 9, 15),
      typeConge: 'Exceptionnel',
      dateDebut: DateTime(2026, 6, 12),
      dateFin: DateTime(2026, 6, 14),
      telephone: '0661234567',
      adresse: 'Errachidia',
      soldeDisponible: 17,
      motif: 'Événement familial.',
    ),
    ManagerLeaveRequest(
      id: 2,
      agentName: 'Ali Abidi',
      matricule: '247542',
      grade: 'Agent',
      service: 'Services RH',
      division: 'Division Ressources',
      situation: 'Titulaire',
      dateDemande: DateTime(2026, 6, 10, 10, 30),
      typeConge: 'Annuel',
      dateDebut: DateTime(2026, 6, 24),
      dateFin: DateTime(2026, 6, 27),
      remplacant: 'Hicham Amraoui',
      telephone: '0678543267',
      adresse: 'Errachidia',
      soldeDisponible: 17,
      motif: 'Congé annuel.',
    ),
    ManagerLeaveRequest(
      id: 3,
      agentName: 'Ali Abidi',
      matricule: '247542',
      grade: 'Agent',
      service: 'Services RH',
      division: 'Division Ressources',
      situation: 'Titulaire',
      dateDemande: DateTime(2026, 6, 28, 8, 50),
      typeConge: 'Maladie',
      dateDebut: DateTime(2026, 7, 1),
      dateFin: DateTime(2026, 7, 5),
      telephone: '0678543267',
      adresse: 'Errachidia',
      soldeDisponible: 17,
      motif:
          'Je sollicite un congé de maladie pour des raisons de santé, conformément à la période indiquée dans ma demande.',
      status: ManagerRequestStatus.validee,
    ),
    ManagerLeaveRequest(
      id: 4,
      agentName: 'Ali Abidi',
      matricule: '247542',
      grade: 'Agent',
      service: 'Services RH',
      division: 'Division Ressources',
      situation: 'Titulaire',
      dateDemande: DateTime(2026, 6, 30, 14, 20),
      typeConge: 'Annuel',
      dateDebut: DateTime(2026, 7, 15),
      dateFin: DateTime(2026, 7, 19),
      remplacant: 'Hicham Amraoui',
      telephone: '0678543267',
      adresse: 'Errachidia',
      soldeDisponible: 17,
      motif: 'Congé annuel.',
      status: ManagerRequestStatus.refusee,
      motifRefus:
          "La période demandée coïncide avec une activité nécessitant la mobilisation de toute l'équipe.",
    ),
  ];

  final List<ManagerMissionRequest> _missions = [
    ManagerMissionRequest(
      id: 1,
      agentName: 'Hicham Amraoui',
      matricule: '247678',
      grade: 'Agent',
      service: 'Service Maintenance',
      division: 'Division Industrielle',
      situation: 'Titulaire',
      dateDemande: DateTime(2026, 7, 8, 8, 22),
      objet: 'Réunion de coordination',
      trajet: 'Fès – Errachidia',
      dateAller: DateTime(2026, 7, 8),
      dateRetour: DateTime(2026, 7, 9),
      transport: 'Véhicule de service',
      observations:
          "Réunion de coordination avec les services administratifs afin d'assurer le suivi des dossiers du personnel.",
    ),
    ManagerMissionRequest(
      id: 2,
      agentName: 'Ali Abidi',
      matricule: '247542',
      grade: 'Agent',
      service: 'Services RH',
      division: 'Division Ressources',
      situation: 'Titulaire',
      dateDemande: DateTime(2026, 7, 6, 9, 0),
      objet: 'Mission de représentation',
      trajet: 'Errachidia',
      dateAller: DateTime(2026, 7, 7),
      dateRetour: DateTime(2026, 7, 8),
      transport: 'Véhicule personnel',
      observations:
          "Représentation de la direction lors d'une réunion et d'un événement officiel.",
      status: ManagerRequestStatus.validee,
    ),
  ];

  final List<ManagerNotification> _notifications = [
    ManagerNotification(
      id: 1,
      message: 'Nouvelle demande de congé (exceptionnel) de Hicham Amraoui.',
      date: DateTime(2026, 7, 8, 8, 45),
      type: ManagerNotificationType.nouvelleDemande,
    ),
    ManagerNotification(
      id: 2,
      message:
          'Nouvelle demande de mission (réunion de coordination) de Hicham Amraoui.',
      date: DateTime(2026, 7, 8, 8, 22),
      type: ManagerNotificationType.nouvelleDemande,
    ),
    ManagerNotification(
      id: 3,
      message: 'Vous avez validé la demande de mission de Ali Abidi.',
      date: DateTime(2026, 7, 7, 16, 10),
      type: ManagerNotificationType.validation,
      isRead: true,
    ),
    ManagerNotification(
      id: 4,
      message:
          "Vous avez refusé la demande de congé de Ali Abidi. Motif : la période demandée coïncide avec une activité nécessitant la mobilisation de toute l'équipe.",
      date: DateTime(2026, 7, 6, 15, 3),
      type: ManagerNotificationType.refus,
      isRead: true,
    ),
    ManagerNotification(
      id: 5,
      message: 'Vous avez validé la demande de congé de Ali Abidi.',
      date: DateTime(2026, 7, 3, 12, 41),
      type: ManagerNotificationType.validation,
      isRead: true,
    ),
  ];

  // ---------- Lecture ----------

  List<ManagerLeaveRequest> get leaves => List.unmodifiable(_leaves);
  List<ManagerMissionRequest> get missions => List.unmodifiable(_missions);
  List<ManagerNotification> get notifications =>
      List.unmodifiable(_notifications);

  // Nombres affichés sur la barre du bas.
  int get pendingLeaves => _leaves
      .where((l) => l.status == ManagerRequestStatus.enAttente)
      .length;
  int get pendingMissions => _missions
      .where((m) => m.status == ManagerRequestStatus.enAttente)
      .length;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // ---------- Décisions ----------

  void decideLeave(int id, {required bool valider, String? motif}) {
    final i = _leaves.indexWhere((l) => l.id == id);
    if (i == -1) return;
    final leave = _leaves[i];
    leave.status =
        valider ? ManagerRequestStatus.validee : ManagerRequestStatus.refusee;
    leave.motifRefus = valider ? null : motif;
    _ajouterNotification(
      'la demande de congé de ${leave.agentName}',
      valider,
      motif,
    );
    notifyListeners(); // prévient les écrans
  }

  void decideMission(int id, {required bool valider, String? motif}) {
    final i = _missions.indexWhere((m) => m.id == id);
    if (i == -1) return;
    final mission = _missions[i];
    mission.status =
        valider ? ManagerRequestStatus.validee : ManagerRequestStatus.refusee;
    mission.motifRefus = valider ? null : motif;
    _ajouterNotification(
      'la demande de mission de ${mission.agentName}',
      valider,
      motif,
    );
    notifyListeners();
  }

  // ---------- Notifications ----------

  Set<int> get nouvelles => Set.unmodifiable(_nouvelles);

  // Le responsable ouvre l'onglet Notifications : toutes les notifications
  // sont vues (la pastille disparaît tout de suite). On garde en mémoire
  // lesquelles étaient nouvelles pour les montrer d'une autre couleur.
  void openNotifications() {
    _nouvelles
      ..clear()
      ..addAll(_notifications.where((n) => !n.isRead).map((n) => n.id));
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  // Le responsable quitte l'onglet : la prochaine fois, plus rien n'est "nouveau".
  void leaveNotifications() {
    if (_nouvelles.isEmpty) return;
    _nouvelles.clear();
    notifyListeners();
  }

  void markRead(int id) {
    final i = _notifications.indexWhere((n) => n.id == id);
    if (i == -1 || _notifications[i].isRead) return;
    _notifications[i].isRead = true;
    notifyListeners();
  }

  void markAllRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void _ajouterNotification(String demande, bool valider, String? motif) {
    final message = valider
        ? 'Vous avez validé $demande.'
        : 'Vous avez refusé $demande. Motif : $motif';
    // La plus récente en premier, déjà lue : c'est le responsable qui vient d'agir.
    _notifications.insert(
      0,
      ManagerNotification(
        id: _prochainId++,
        message: message,
        date: DateTime.now(),
        type: valider
            ? ManagerNotificationType.validation
            : ManagerNotificationType.refus,
        isRead: true,
      ),
    );
  }
}