import 'package:flutter/material.dart';
import 'package:resachev_client/models/usr.dart';
import 'package:resachev_client/screens/main_app/modification_info_user.dart';
import 'package:resachev_client/screens/screen_login/log_user.dart';
import 'package:resachev_client/services/api/gestionUsr/usr_api.dart';
import 'package:resachev_client/services/gestion_token/token.dart';
import 'package:resachev_client/utils/gestion_theme.dart';
import 'package:resachev_client/widgets/info_user/user_infocard.dart';

// Écran des paramètres de l'application
class ParamApp extends StatefulWidget {
  const ParamApp({super.key});

  @override
  State<ParamApp> createState() => _ParamAppState();
}

class _ParamAppState extends State<ParamApp> {
  // Valeur du switch : vrai si le thème clair est actif
  bool light = true;

  // Informations de l'utilisateur renvoyées par l'API (null tant qu'elles ne sont pas chargées)
  User? userInfo;
  // Vrai pendant l'appel à l'API : affiche le rond de chargement
  bool isLoading = true;
  // Vrai si l'utilisateur est connecté avec un token valide
  bool isLog = false;

  @override
  void initState() {
    super.initState();
    // Synchronise le switch avec le thème sauvegardé
    light = themeController.value == ThemeMode.light;
    // Appel à l'API dès l'ouverture de l'écran
    _loadUserInfo();
  }

  // Récupère les informations de l'utilisateur connecté via l'API
  Future<void> _loadUserInfo() async {
    final token = await GestionToken.getToken();
    if (token != null && token.isNotEmpty) {
      User? info;
      try {
        info = await UsrApi.rechercherInfoUsr();
      } catch (_) {
        // Erreur réseau (serveur injoignable…) : on considère l'utilisateur non connecté
        info = null;
      }
      // L'écran a pu être quitté pendant l'appel à l'API
      if (!mounted) return;
      setState(() {
        userInfo = info;
        isLoading = false;
        // info est null si le token a été refusé (401, token supprimé) ou en cas d'erreur
        isLog = info != null;
      });
    } else {
      // Pas de token enregistré : l'utilisateur n'est pas connecté
      if (!mounted) return;
      setState(() {
        isLoading = false;
        isLog = false;
      });
    }
  }

  // Ouvre l'écran de modification et récupère l'utilisateur modifié au retour
  Future<void> _modificationUserInfo() async {
    final updatedUser = await Navigator.push<User>(
      context,
      MaterialPageRoute(builder: (_) => MajInfoUsr(user: userInfo!)),
    );
    // null si l'utilisateur est revenu en arrière sans enregistrer
    if (updatedUser != null) {
      setState(() {
        userInfo = updatedUser;
      });
    }
  }

  // Carte affichée quand l'utilisateur n'est pas connecté
  Widget _carteNonConnecte() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Vous n\'êtes pas connecté.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Connectez-vous pour afficher vos informations.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginUtilisateur(),
                  ),
                );
              },
              child: const Text('Se connecter'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const Card(
          margin: EdgeInsets.all(12),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Gestion des paramètres de l\'application',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        // Informations de l'utilisateur : chargement, carte ou message « non connecté »
        Container(
          margin: const EdgeInsets.all(4),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : (isLog && userInfo != null)
                    ? UserInfoCard(
                        user: userInfo!,
                        onEdit: _modificationUserInfo,
                      )
                    : _carteNonConnecte(),
          ),
        ),
        Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  light ? 'Passer en mode sombre' : 'Passer en mode clair',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Switch(
                  value: light,
                  onChanged: (bool value) {
                    setState(() {
                      light = value;
                    });
                    themeController.toggleTheme();
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
