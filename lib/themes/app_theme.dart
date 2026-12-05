import 'package:flutter/material.dart';


class AppTheme {
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
  
    scaffoldBackgroundColor: const Color(0xFFF5F5F3),
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF185FA5), 
      onPrimary: Colors.white,
      secondary: Color(0xFF185FA5),
      onSecondary: Colors.white,
      error: Color(0xFFA32D2D),
      onError: Colors.white,
      surface: Color(0xFFFFFFFF), 
      onSurface: Color(0xFF1F1F1E), 
      onSurfaceVariant: Color(0xFF6B6A66), 
      outline: Color(0xFFE3E2DD), 
      primaryContainer: Color(0xFFE6F1FB), 
      onPrimaryContainer: Color(0xFF185FA5),
    ),
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF262625),
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFB5D4F4),
      onPrimary: Color(0xFF042C53),
      secondary: Color(0xFFB5D4F4),
      onSecondary: Color(0xFF042C53),
      error: Color(0xFFF09595),
      onError: Color(0xFF501313),
      surface: Color(0xFF1B1B1A),
      onSurface: Color(0xFFF1EFE8),
      onSurfaceVariant: Color(0xFFA8A69E),
      outline: Color(0xFF3A3A38),
      primaryContainer: Color(0xFF0C447C),
      onPrimaryContainer: Color(0xFFB5D4F4),
    ),
  );
}
