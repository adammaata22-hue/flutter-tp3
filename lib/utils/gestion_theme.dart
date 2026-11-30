import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Classe permettant de passer du thème clair au thème sombre
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.light) {
    _loadTheme();
  }

  // Charge le thème sauvegardé sur l'appareil
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('theme_dark') ?? false;
    value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  // Change le thème et le sauvegarde
  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();

    if (value == ThemeMode.light) {
      value = ThemeMode.dark;
      await prefs.setBool('theme_dark', true);
    } else {
      value = ThemeMode.light;
      await prefs.setBool('theme_dark', false);
    }
  }
}

final themeController = ThemeController();
