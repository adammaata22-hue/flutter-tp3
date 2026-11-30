import 'package:flutter/material.dart';
import 'package:resachev_client/widgets/custom_icons.dart';

// Barre de navigation en bas de l'application
class BottomNavbar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onDestinationSelected;

  const BottomNavbar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  Future<void> _verifValidite(BuildContext context, int index) async {
    onDestinationSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) => _verifValidite(context, index),
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      destinations: const [
        NavigationDestination(
          selectedIcon: Icon(Icons.home),
          icon: Icon(Icons.home_outlined),
          label: 'Accueil',
        ),
        NavigationDestination(
          selectedIcon: Icon(CustomIcons.calendar_circled),
          icon: Icon(CustomIcons.calendar),
          label: 'Liste des reservations',
        ),
        NavigationDestination(
          selectedIcon: Icon(Icons.settings),
          icon: Icon(Icons.settings_outlined),
          label: 'Paramètres',
        ),
      ],
    );
  }
}
