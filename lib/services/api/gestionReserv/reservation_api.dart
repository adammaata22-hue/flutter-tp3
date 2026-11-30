import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:resachev_client/models/reservation.dart';
import 'package:resachev_client/services/api/config.dart';
import 'package:resachev_client/services/gestion_token/token.dart';

// Classe permettant de faire appel à l'API pour la gestion des rendez-vous
class ReservationApi {
  // Récupère la liste des rendez-vous à partir d'aujourd'hui
  static Future<List<Reservation>> listerReservations() async {
    // Récupération du token de l'utilisateur pour l'authentification
    final token = await GestionToken.getToken();
    if (token == null || token.isEmpty) {
      return [];
    }

    // Construction de l'URL de l'API pour récupérer les réservations de l'utilisateur
    final response = await http.get(
      Uri.parse('${AppConfig.apiBaseUrl}/mobile/rdv'),
      headers: {
        'accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    // Token invalide ou expiré : on le supprime de l'appareil
    if (response.statusCode == 401) {
      await GestionToken.logout();
      return [];
    }
    // Autre erreur du serveur : on la remonte au FutureBuilder (snapshot.hasError)
    if (response.statusCode != 200) {
      throw Exception('Erreur serveur (${response.statusCode})');
    }

    try {
      // Décodage de la réponse JSON de l'API
      final decoded = json.decode(response.body);

      List<dynamic> listeBrute = [];
      // Vérification si la réponse est une liste
      if (decoded is List) {
        listeBrute = decoded;
      }
      // Convertion des données en objets Reservation
      return listeBrute
          .whereType<Map<String, dynamic>>()
          .map(Reservation.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
