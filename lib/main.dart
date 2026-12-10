import 'package:flutter/material.dart';

import 'screens/manager/manager_main_screen.dart';
import 'services/theme_service.dart';
import 'themes/app_theme.dart';

// Point de départ de l'application.
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder "écoute" le mode (clair / sombre).
    // Quand le mode change, l'application se reconstruit avec le bon thème.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Espace responsable',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          // Pour tester : on ouvre directement l'espace administrateur.
          home: const  ManagerMainScreen(),
        );
      },
    );
  }
}