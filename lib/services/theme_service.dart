import'package:flutter/material.dart';
class ThemeService {
  static final ValueNotifier<ThemeMode> themeMode=
  ValueNotifier<ThemeMode>(ThemeMode.light);
  static void toggle(){
    themeMode.value = themeMode.value ==ThemeMode.light
    ?ThemeMode.dark
    : ThemeMode.light ;

  }
}