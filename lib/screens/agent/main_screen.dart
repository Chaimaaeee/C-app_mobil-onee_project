import 'package:flutter/material.dart';

import '../../models/app_page.dart';
import '../../services/notification_service.dart';
import '../../services/request_service.dart';
import '../../services/refresh_loop.dart';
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

  late final _refresh = RefreshLoop(() async {
    await Future.wait([RequestService.refresh(), NotificationService.refresh()]);
  });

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

  Future<void> _update(bool notifications) async {
    try {
      if (notifications) {
        await NotificationService.refresh();
      } else {
        await RequestService.refresh();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _showNotifications
        ? notificationsPage.title
        : bottomPages[_currentIndex].title;

    return Scaffold(
      appBar: AppTopBar(
        title: title,
        onNotificationsTap: () {
          setState(() => _showNotifications = true);
          _update(true);
        },
      ),
      body: _showNotifications
          ? const NotificationsScreen()
          : _pages[_currentIndex],
      bottomNavigationBar: AppBottomNav(
        currentIndex: _showNotifications ? -1 : _currentIndex,
        onTap: (index) => setState(() {
          if (index == 2) _update(false);
          _currentIndex = index;
          _showNotifications = false;
        }),
      ),
    );
  }
}
