import 'package:flutter/material.dart';
import 'package:resachev_client/models/usr.dart';
import 'package:resachev_client/screens/main_app/modification_info_user.dart';
import 'package:resachev_client/widgets/info_user/info_ligne_user.dart';

// Carte affichant les informations de l'utilisateur
class UserInfoCard extends StatelessWidget {
  final User user;
  const UserInfoCard({super.key, required this.user});

  String get _initials {
    final p = (user.prenom != null && user.prenom!.isNotEmpty)
        ? user.prenom!.substring(0, 1)
        : '';
    final n = (user.nom != null && user.nom!.isNotEmpty)
        ? user.nom!.substring(0, 1)
        : '';
    return (p + n).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              child: Text(_initials, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(height: 12),
            InfoLigneUser(
              icone: Icons.person,
              label: 'Prénom',
              valeur: user.prenom ?? '',
            ),
            // Champs ajoutés : nom et adresse email
            InfoLigneUser(
              icone: Icons.badge,
              label: 'Nom',
              valeur: user.nom ?? '',
            ),
            InfoLigneUser(
              icone: Icons.email,
              label: 'Email',
              valeur: user.email ?? '',
            ),
            const SizedBox(height: 12),
            // Bouton ouvrant le formulaire de modification
            FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MajInfoUsr(user: user),
                  ),
                );
              },
              child: const Text('Modifier'),
            ),
          ],
        ),
      ),
    );
  }
}
