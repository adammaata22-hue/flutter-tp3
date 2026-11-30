import 'package:flutter/material.dart';
import 'package:resachev_client/models/usr.dart';
import 'package:resachev_client/services/api/gestionUsr/usr_api.dart';

// Écran permettant de modifier les informations de l'utilisateur
class MajInfoUsr extends StatefulWidget {
  final User user;
  const MajInfoUsr({super.key, required this.user});

  @override
  State<MajInfoUsr> createState() => _MajInfoUsrState();
}

class _MajInfoUsrState extends State<MajInfoUsr> {
  // Un contrôleur par champ du formulaire
  final TextEditingController _nomModifUser = TextEditingController();
  final TextEditingController _prenomModifUser = TextEditingController();
  final TextEditingController _emailModifUser = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pré-remplit les champs avec les informations actuelles de l'utilisateur
    _nomModifUser.text = widget.user.nom ?? '';
    _prenomModifUser.text = widget.user.prenom ?? '';
    _emailModifUser.text = widget.user.email ?? '';
  }

  @override
  void dispose() {
    _nomModifUser.dispose();
    _prenomModifUser.dispose();
    _emailModifUser.dispose();
    super.dispose();
  }

  // Envoie les modifications à l'API
  Future<void> _save() async {
    try {
      final result = await UsrApi.updateProfile(
        nomUsr: _nomModifUser.text.trim(),
        prenomUsr: _prenomModifUser.text.trim(),
        emailUsr: _emailModifUser.text.trim(),
      );

      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Échec de la mise à jour du profil')),
        );
        return;
      }
      // Retour à l'écran précédent en renvoyant l'utilisateur modifié
      Navigator.pop(context, result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la mise à jour du profil: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier les informations utilisateur'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nomModifUser,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Nom',
                        hintText: 'Entrez votre nom',
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _prenomModifUser,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Prénom',
                        hintText: 'Entrez votre prénom',
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _emailModifUser,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Email',
                        hintText: 'Entrez votre adresse mail',
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
