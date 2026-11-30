// Data class représentant un utilisateur
class User {
  final int idutilisateur;
  final int? idrole;
  final String? nom;
  final String? prenom;
  final String? email;

  User({
    required this.idutilisateur,
    required this.idrole,
    required this.nom,
    required this.prenom,
    required this.email,
  });

  // Convertit le JSON renvoyé par l'API en objet User
  factory User.fromJson(Map<String, dynamic> json) {
    int parseId(dynamic value) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return User(
      idutilisateur: parseId(json['idutilisateur']),
      idrole: parseId(json['idrole']),
      nom: json['nom']?.toString(),
      prenom: json['prenom']?.toString(),
      email: json['email']?.toString(),
    );
  }
}
