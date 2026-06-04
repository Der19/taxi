// lib/services/trading/recommendation_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../Shared_Configs/shared_config.dart';

class RecommendationService {
  /// Récupère la liste des recommandations IA depuis l’API DRF.
  /// Retourne [] si serveur répond 204 (pas de reco dispo).
  Future<List<dynamic>> fetchRecommendations(String token) async {
    final uri = Uri.parse(ApiEndpoints.recommendStocks());

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    if (response.statusCode == 200) {
      // JSON array classique
      return json.decode(response.body) as List<dynamic>;
    } else if (response.statusCode == 204) {
      // Pas de contenu → on retourne une liste vide
      return [];
    } else {
      throw Exception(
        'Erreur chargement recommandations '
            '(${response.statusCode}): ${response.body}',
      );
    }
  }
}
