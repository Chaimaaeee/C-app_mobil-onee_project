import'package:flutter/material.dart';
class AppPage {
  final String title;
  final IconData icone;
  AppPage({
    required this.title,
    required this.icone,
  });
}
  final List<AppPage> bottomPages = [
  AppPage(title: 'Accueil', icone: Icons.home_outlined),
  AppPage(title: 'Demander', icone: Icons.note_add_outlined),
  AppPage(title: 'Suivi', icone: Icons.list_alt_outlined),
  AppPage(title: 'Profil', icone: Icons.person_outline),
];
// la partie de top bar 
final AppPage notificationsPage = AppPage(
  title: 'Notifications',
  icone: Icons.notifications_none,
);

