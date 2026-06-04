// lib/services/portfolio_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../Shared_Configs/shared_config.dart';

/// Service pour gérer la récupération des containers et positions du portefeuille.
// lib/services/portfolio_service.dart

class PortfolioService {
  /// Récupère la liste des containers (vos portefeuilles).
  Future<List<Map<String, dynamic>>> fetchContainers(String token) async {
    final uri = Uri.parse(ApiEndpoints.portfolioContainers());
    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Erreur chargement containers (${response.statusCode}): ${response.body}');
    }

    final decoded = json.decode(response.body);
    // Si DRF renvoie un dict paginé, on prend decoded['results'], sinon on prend directement la liste
    final rawList = (decoded is Map && decoded['results'] != null)
        ? decoded['results'] as List<dynamic>
        : decoded as List<dynamic>;

    return rawList.map((e) => e as Map<String, dynamic>).toList();
  }

  /// Récupère les positions du container spécifié par [containerId].
  Future<List<Map<String, dynamic>>> fetchPositions(
      String token,
      int containerId,
      ) async {
    final uri = Uri.parse(ApiEndpoints.positions(containerId));
    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Erreur chargement positions (${response.statusCode}): ${response.body}');
    }

    final decoded = json.decode(response.body);
    final rawList = (decoded is Map && decoded['results'] != null)
        ? decoded['results'] as List<dynamic>
        : decoded as List<dynamic>;

    return rawList.map((e) => e as Map<String, dynamic>).toList();
  }

  /// Récupère directement la liste des positions du premier container disponible.
  Future<List<Map<String, dynamic>>> getPortfolio(String token) async {
    final containers = await fetchContainers(token);
    if (containers.isEmpty) return [];
    final containerId = containers.first['id'] as int;
    return fetchPositions(token, containerId);
  }
}


