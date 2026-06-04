// lib/services/backtest_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../Shared_Configs/shared_config.dart';

class BacktestService {
  /// Récupère les résultats de backtest pour une liste de [tickers]
  /// entre [start] et [end] (au format YYYY-MM-DD).
  Future<List<dynamic>> fetchBacktestResults(
      String token,
      List<String> tickers,
      String start,
      String end,
      ) async {
    // Construire la query string
    final tickersQuery = tickers
        .map((t) => 'tickers=${Uri.encodeComponent(t)}')
        .join('&');

    // Exemple : http://…:8000/ddfinance/backtest/?tickers=AAPL&…&start=…&end=…
    final uri = Uri.parse(
      '${ApiEndpoints.backtest()}?$tickersQuery&start=$start&end=$end',
    );

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token', // ⚠️ Token, pas Bearer
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as List<dynamic>;
    } else {
      throw Exception(
        'Erreur chargement backtest (${response.statusCode}): ${response.body}',
      );
    }
  }
}
