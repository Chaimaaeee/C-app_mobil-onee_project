import 'package:flutter/material.dart';

import '../../models/manager/manager_page.dart';
import '../../services/manager_service.dart';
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

  // Les pages, dans le même ordre que managerPages.
  static const List<Widget> _pages = [
    ManagerLeavesScreen(),
    ManagerMissionsScreen(),
    ManagerNotificationsScreen(),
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
          appBar: ManagerTopBar(title: managerPages[_index].title),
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
            onTap: (i) => setState(() => _index = i),
          ),
        );
      },
    );
  }
}