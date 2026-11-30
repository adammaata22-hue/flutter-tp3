import 'package:flutter/material.dart';
import 'package:resachev_client/screens/affichage.dart';
import 'package:resachev_client/services/api/config.dart';
import 'package:resachev_client/utils/gestion_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Écoute le ThemeController pour changer de thème à la volée
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'ResaChev client',
          debugShowCheckedModeBanner: false,

          // Thème clair
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.light,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: Colors.blue.shade50,
              indicatorColor: Colors.blue,
              iconTheme: WidgetStateProperty.all(
                const IconThemeData(color: Colors.black),
              ),
              labelTextStyle: WidgetStateProperty.all(
                const TextStyle(color: Colors.black),
              ),
            ),
          ),

          // Thème sombre
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: Colors.grey.shade900,
              indicatorColor: Colors.blue,
              iconTheme: WidgetStateProperty.all(
                const IconThemeData(color: Colors.white),
              ),
              labelTextStyle: WidgetStateProperty.all(
                const TextStyle(color: Colors.white),
              ),
            ),
          ),

          themeMode: themeMode,
          home: const PageLogP(),
        );
      },
    );
  }
}
