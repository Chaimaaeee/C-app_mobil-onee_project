import 'package:flutter/material.dart';

import '../../models/smc/smc_page.dart';
import '../../services/smc/mission_request_service.dart';
import '../../services/refresh_loop.dart';
import '../../widgets/logout_action.dart'; // TON fichier de déconnexion (confirmAndLogout) : adapte ce chemin si besoin
import '../../widgets/smc/smc_bottom_nav_bar.dart';
import '../../widgets/smc/smc_top_bar.dart';
import 'smc_assignments_screen.dart';
import 'smc_fleet_screen.dart';
import 'smc_mission_screen.dart';

// Écran principal de l'espace SMC :
// barre du haut (thème, nom de la page, déconnexion) + page + barre du bas.
class SmcMainScreen extends StatefulWidget {
  const SmcMainScreen({super.key});

  @override
  State<SmcMainScreen> createState() => _SmcMainScreenState();
}

class _SmcMainScreenState extends State<SmcMainScreen> {
  int _index = 0; // onglet choisi

  // Les pages, dans le même ordre que smcPages.
  static const List<Widget> _pages = [
    SmcFleetScreen(),
    SmcMissionsScreen(),
    SmcAssignmentsScreen(),
  ];

  late final _refresh = RefreshLoop(MissionRequestService.instance.refresh);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SmcTopBar(
        title: smcPages[_index].title,
        // Ton fichier de déconnexion : confirmation, AuthService.logout(),
        // puis retour à la page de connexion.
        onLogout: () => confirmAndLogout(context),
      ),
      // IndexedStack garde chaque page en mémoire : le filtre et la
      // recherche sont conservés quand on change d'onglet.
      body: IndexedStack(index: _index, children: _pages),
      // La barre du bas écoute le service : la pastille se met à jour toute seule.
      bottomNavigationBar: ListenableBuilder(
        listenable: MissionRequestService.instance,
        builder: (context, _) => SmcBottomNav(
          currentIndex: _index,
          pendingCount: MissionRequestService.instance.pendingMissionsCount,
          onTap: (i) {
            setState(() => _index = i);
            _refresh.refresh();
          },
        ),
      ),
    );
  }
}