// lib/services/global_score_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../Shared_Configs/shared_config.dart';

class GlobalScoreService {
  /// Récupère le score global IA pour le [symbol] donné
  Future<Map<String, dynamic>> fetchGlobalScore(
      String token,
      String symbol,
      ) async {
    // Exemple : http://…:8000/ddfinance/ai/global-score/AAPL/
    final uri = Uri.parse(ApiEndpoints.globalScore(symbol));

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token', // ⚠️ TokenAuthentication
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        'Erreur chargement score global pour $symbol (${response.statusCode})',
      );
    }
  }
}
