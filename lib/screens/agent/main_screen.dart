
import 'package:flutter/material.dart';

import '../../models/app_page.dart';
import '../../widgets/agent/app_bottom_nav.dart';
import '../../widgets/agent/app_top_bar.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'request_screen.dart';
import 'track_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _showNotifications = false;

  final List<Widget> _pages = const [
    HomeScreen(),
    RequestScreen(),
    TrackScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final title = _showNotifications
        ? notificationsPage.title
        : bottomPages[_currentIndex].title;

    return Scaffold(
      appBar: AppTopBar(
        title: title,
        onNotificationsTap: () =>
            setState(() => _showNotifications = true),
      ),
      body: _showNotifications
          ? const NotificationsScreen()
          : _pages[_currentIndex],
      bottomNavigationBar: AppBottomNav(
        currentIndex: _showNotifications ? -1 : _currentIndex,
        onTap: (index) => setState(() {
          _currentIndex = index;
          _showNotifications = false;
        }),
      ),
    );
  }
}
