import 'package:flutter/material.dart';

import '../../models/admin_page.dart';
import '../../widgets/admin/admin_bottom_nav.dart';
import '../../widgets/admin/admin_top_bar.dart';
import 'admin_requests_screen.dart';
import 'admin_structure_screen.dart';
import 'admin_users_screen.dart';

// Écran principal de l'espace administrateur : il contient la barre du haut,
// la barre du bas et affiche au milieu la page choisie.
class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _currentIndex = 0; // page active

  // Les pages, dans le même ordre que la barre du bas.
  final List<Widget> _pages = const [
    AdminUsersScreen(),
    AdminStructureScreen(),
    AdminRequestsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AdminTopBar(
        title: adminPages[_currentIndex].title,
        // Retour à la page de choix (cet écran a été ouvert par-dessus).
        onBack: () => Navigator.pop(context),
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: AdminBottomNav(
        selectedIndex: _currentIndex,
        onSelected: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}