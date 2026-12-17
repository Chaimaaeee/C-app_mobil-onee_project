import 'package:flutter/foundation.dart';
import 'api.dart';

import '../models/manager/manager_leave_request.dart';
import '../models/manager/manager_mission_request.dart';
import '../models/manager/manager_notification.dart';
import '../models/manager/manager_request_status.dart';

class ManagerService extends ChangeNotifier {
  ManagerService._();
  static final ManagerService instance = ManagerService._();

  final _leaves = <ManagerLeaveRequest>[];
  final _missions = <ManagerMissionRequest>[];
  final _notifications = <ManagerNotification>[];
  final _nouvelles = <int>{};
  void clear() {
    _leaves.clear();
    _missions.clear();
    _notifications.clear();
    _nouvelles.clear();
    notifyListeners();
  }

  Future<void> refresh() async {
    final rows = await Api.list('/validations/demandes');
    final alerts = await Api.list('/notifications');
    clear();
    for (final r in rows) {
      final a = r['agent'], c = r['conge'], m = r['mission'];
      if (c != null) {
        final rep = c['remplacant'];
        _leaves.add(
          ManagerLeaveRequest(
            id: r['id'],
            agentName: "${a['prenom']} ${a['nom']}",
            matricule: a['matricule'],
            grade: '—',
            service: a['service']?['nom_service'] ?? '—',
            division: a['division']?['nom_division'] ?? '—',
            situation: a['situation'] ?? '—',
            dateDemande: DateTime.parse(r['created_at']).toLocal(),
            typeConge: c['type_conge'],
            dateDebut: Api.day(c['date_debut']),
            dateFin: Api.day(c['date_fin']),
            soldeDisponible:
                num.tryParse("${a['solde']?['solde_disponible']}") ?? 0,
            motif: c['motif'] ?? '',
            telephone: a['telephone'],
            adresse: c['adresse_residence'],
            remplacant: rep == null ? null : "${rep['prenom']} ${rep['nom']}",
          ),
        );
      } else if (m != null) {
        _missions.add(
          ManagerMissionRequest(
            id: r['id'],
            agentName: "${a['prenom']} ${a['nom']}",
            matricule: a['matricule'],
            grade: '—',
            service: a['service']?['nom_service'] ?? '—',
            division: a['division']?['nom_division'] ?? '—',
            situation: a['situation'] ?? '—',
            dateDemande: DateTime.parse(r['created_at']).toLocal(),
            objet: m['objet_mission'],
            trajet: "${m['ville_depart']} → ${m['ville_destination']}",
            dateAller: Api.day(m['date_aller']),
            dateRetour: Api.day(m['date_retour']),
            transport: m['type_transport'] ?? '',
            observations: m['observations'] ?? '',
          ),
        );
      }
    }
    for (final n in alerts) {
      _notifications.add(
        ManagerNotification(
          id: n['id'],
          message: n['message'],
          date: DateTime.parse(n['date_envoi']).toLocal(),
          type: ManagerNotificationType.nouvelleDemande,
          isRead: n['est_lue'],
        ),
      );
    }
    notifyListeners();
  }
  // ---------- Lecture ----------

  List<ManagerLeaveRequest> get leaves => List.unmodifiable(_leaves);
  List<ManagerMissionRequest> get missions => List.unmodifiable(_missions);
  List<ManagerNotification> get notifications =>
      List.unmodifiable(_notifications);

  // Nombres affichés sur la barre du bas.
  int get pendingLeaves =>
      _leaves.where((l) => l.status == ManagerRequestStatus.enAttente).length;
  int get pendingMissions =>
      _missions.where((m) => m.status == ManagerRequestStatus.enAttente).length;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // ---------- Décisions ----------

  Future<void> decideLeave(
    int id, {
    required bool valider,
    String? motif,
  }) async {
    await Api.call(
      "/validations/$id/${valider ? 'accepter' : 'refuser'}",
      method: 'POST',
      body: {'commentaire': motif},
    );
    final i = _leaves.indexWhere((l) => l.id == id);
    if (i == -1) return;
    final leave = _leaves[i];
    leave.status = valider
        ? ManagerRequestStatus.validee
        : ManagerRequestStatus.refusee;
    leave.motifRefus = valider ? null : motif;
    notifyListeners(); // prévient les écrans
  }

  Future<void> decideMission(
    int id, {
    required bool valider,
    String? motif,
  }) async {
    await Api.call(
      "/validations/$id/${valider ? 'accepter' : 'refuser'}",
      method: 'POST',
      body: {'commentaire': motif},
    );
    final i = _missions.indexWhere((m) => m.id == id);
    if (i == -1) return;
    final mission = _missions[i];
    mission.status = valider
        ? ManagerRequestStatus.validee
        : ManagerRequestStatus.refusee;
    mission.motifRefus = valider ? null : motif;
    notifyListeners();
  }

  // ---------- Notifications ----------

  Set<int> get nouvelles => Set.unmodifiable(_nouvelles);

  // Le responsable ouvre l'onglet Notifications : toutes les notifications
  // sont vues (la pastille disparaît tout de suite). On garde en mémoire
  // lesquelles étaient nouvelles pour les montrer d'une autre couleur.
  Future<void> openNotifications() async {
    if (unreadCount == 0) return;
    try {
      await Api.call('/notifications/tout-lu', method: 'PUT');
    } catch (_) {
      return;
    }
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

  Future<void> markRead(int id) async {
    try {
      await Api.call('/notifications/$id/lue', method: 'PUT');
    } catch (_) {
      return;
    }
    final i = _notifications.indexWhere((n) => n.id == id);
    if (i == -1 || _notifications[i].isRead) return;
    _notifications[i].isRead = true;
    notifyListeners();
  }

  Future<void> markAllRead() async {
    try {
      await Api.call('/notifications/tout-lu', method: 'PUT');
    } catch (_) {
      return;
    }
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }
}
