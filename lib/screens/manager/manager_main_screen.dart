
import 'package:flutter/material.dart';

import '../../models/manager/manager_page.dart';
import '../../models/manager/manager_notification.dart';
import '../../services/manager_service.dart';
import '../../services/refresh_loop.dart';
import '../../widgets/logout_action.dart';
import '../../widgets/manager/manager_bottom_nav.dart';
import '../../widgets/manager/manager_top_bar.dart';
import 'manager_leave_screen.dart';
import 'manager_mission_screen.dart';
import 'manager_notification_screen.dart';

// Écran principal de l'espace responsable :
// barre du haut + page au milieu + barre du bas.
class ManagerMainScreen extends StatefulWidget {
  const ManagerMainScreen({super.key});

  @override
  State<ManagerMainScreen> createState() => _ManagerMainScreenState();
}

class _ManagerMainScreenState extends State<ManagerMainScreen> {
  int _index = 0; // onglet choisi

  // Position de l'onglet Notifications dans la barre du bas.
  static const int _notificationsIndex = 2;

  // Les pages, dans le même ordre que managerPages.
  late final _refresh = RefreshLoop(ManagerService.instance.refresh);

  @override
  void initState() {
    super.initState();
    _refresh.refresh();
  }

  @override
  void dispose() {
    _refresh.dispose();
    super.dispose();
  }

  final _leavesKey = GlobalKey<ManagerLeavesScreenState>();
  final _missionsKey = GlobalKey<ManagerMissionsScreenState>();

  Future<void> _openRequest(ManagerNotification notification) async {
    final service = ManagerService.instance;
    await service.markRead(notification.id);
    try { await service.refresh(); } catch (_) {}
    if (!mounted) return;
    service.leaveNotifications();
    final isLeave = notification.demandeType == 'conge';
    setState(() => _index = isLeave ? 0 : 1);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final id = notification.demandeId;
    final opened = id != null && (isLeave
        ? _leavesKey.currentState?.openRequest(id) == true
        : _missionsKey.currentState?.openRequest(id) == true);
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demande indisponible.')));
    }
  }

  List<Widget> get _pages => [
    ManagerLeavesScreen(key: _leavesKey),
    ManagerMissionsScreen(key: _missionsKey),
    ManagerNotificationsScreen(onOpenRequest: _openRequest),
  ];

  @override
  Widget build(BuildContext context) {
    // La barre du bas se met à jour toute seule : demandes en attente
    // et notifications non lues.
    return ListenableBuilder(
      listenable: ManagerService.instance,
      builder: (context, _) {
        final service = ManagerService.instance;

        return Scaffold(
          appBar: ManagerTopBar(
            title: managerPages[_index].title,
            onLogout: () => confirmAndLogout(context),
          ),

          // IndexedStack garde chaque page en mémoire : le filtre choisi
          // est conservé quand on change d'onglet.
          body: IndexedStack(index: _index, children: _pages),

          bottomNavigationBar: ManagerBottomNav(
            currentIndex: _index,
            counts: [
              service.pendingLeaves,
              service.pendingMissions,
              service.unreadCount,
            ],
            onTap: (i) {
              if (i == _index) return;

              // Ouvrir l'onglet Notifications : elles sont vues tout de suite.
              if (i == _notificationsIndex) {
                service.openNotifications();
              } else if (_index == _notificationsIndex) {
                service.leaveNotifications();
              }

              setState(() => _index = i);
              _refresh.refresh();
            },
          ),
        );
      },
    );
  }
}
