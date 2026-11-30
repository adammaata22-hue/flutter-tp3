import 'package:flutter/material.dart';
import 'package:resachev_client/screens/screen_login/twofa_user.dart';
import 'package:resachev_client/services/api/gestionUsr/usr_api.dart';
import 'package:resachev_client/widgets/appbar.dart';

// Écran de connexion
class LoginUtilisateur extends StatefulWidget {
  const LoginUtilisateur({super.key});

  @override
  State<LoginUtilisateur> createState() => _LoginUtilisateurState();
}

class _LoginUtilisateurState extends State<LoginUtilisateur> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isPasswordVisible = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    String email = emailController.text;
    String password = passwordController.text;

    if (email.isNotEmpty && password.isNotEmpty) {
      final result = await UsrApi().loginUser(email, password);
      // Vérifie que le widget est toujours actif avant d'utiliser context (Bonne pratique pour éviter les erreurs de contexte)
      if (!mounted) return;

      final message = result?['message']?.toString() ?? '';
      final isSuccess =
          result != null &&
          (result['ok'] == true ||
              message.toLowerCase().contains(
                'un code de vérification a été envoyé par email',
              ));

      if (isSuccess) {
        // Ouvre la page permettant de saisir le code de la double authentification après la connexion
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => TwoFaUser(email: email)),
        );
      } else {
        final message = result?['message'] ?? 'Échec de connexion';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarPrincipal(title: 'Connexion'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Champ de saisie de l'email
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            // Champ de saisie du mot de passe, avec l'icône pour l'afficher ou le masquer
            TextField(
              controller: passwordController,
              obscureText: !isPasswordVisible,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                prefixIcon: const Icon(Icons.lock),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      isPasswordVisible = !isPasswordVisible;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _login,
              child: const Text('Se connecter'),
            ),
          ],
        ),
      ),
    );
  }
}
