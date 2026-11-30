import 'package:flutter/material.dart';
import 'package:resachev_client/screens/main_app/accueil_app.dart';
import 'package:resachev_client/screens/main_app/liste_rdv.dart';
import 'package:resachev_client/screens/main_app/param_app.dart';
import 'package:resachev_client/screens/screen_login/log_user.dart';
import 'package:resachev_client/widgets/appbar.dart';
import 'package:resachev_client/widgets/bottom_bar.dart';

// Page principale : charge l'AppBar, le contenu et la barre de navigation
class PageLogP extends StatefulWidget {
  const PageLogP({super.key});

  @override
  State<PageLogP> createState() => _PageLogPState();
}

class _PageLogPState extends State<PageLogP> {
  // Index pour la navigation
  int currentPageIndex = 0;
  Widget? currentBody;

  @override
  void initState() {
    super.initState();
    currentBody = Accueil(onNavigate: afficherNouvellePage);
  }

  void afficherNouvellePage(Widget nouvellePage) {
    setState(() {
      currentBody = nouvellePage;
    });
  }

  // Change le corps de la page selon l'icône choisie dans la barre du bas
  void _onDestinationSelected(int index) {
    setState(() {
      currentPageIndex = index;
      switch (index) {
        case 0:
          currentBody = Accueil(onNavigate: afficherNouvellePage);
          break;
        case 1:
          currentBody = const ListeRdv();
          break;
        case 2:
          currentBody = const ParamApp();
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Appel de l'AppBar personnalisée
      appBar: AppBarPrincipal(
        actions: [
          // Icône permettant d'aller sur l'écran de connexion
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginUtilisateur(),
                ),
              );
            },
          ),
        ],
      ),

      // Affichage du corps de la page
      body: SafeArea(
        child: currentBody ?? const Center(child: Text('Page introuvable')),
      ),

      // Appel de la barre de navigation personnalisée
      bottomNavigationBar: BottomNavbar(
        currentIndex: currentPageIndex,
        onDestinationSelected: _onDestinationSelected,
      ),
    );
  }
}
