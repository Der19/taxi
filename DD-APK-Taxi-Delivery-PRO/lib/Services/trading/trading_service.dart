// lib/services/trading/trading_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../Shared_Configs/shared_config.dart';

class TradingService {
  /// Exécute un trade manuel (buy ou sell) via ton API Django
  /// - [token] : ton JWT
  /// - [symbol]: ex. "AAPL"
  /// - [side]  : "buy" ou "sell"
  /// - [quantity]: nombre d’actions
  Future<Map<String, dynamic>> executeTrade({
    required String token,
    required String symbol,
    required String side,
    required int quantity,
  }) async {
    final uri = Uri.parse(ApiEndpoints.executeTrade());
    final body = jsonEncode({
      'symbol': symbol,
      'side': side,
      'quantity': quantity,
    });

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
      body: body,
    );

    if (response.statusCode == 200) {
      // Trade OK : on renvoie le JSON
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    // Pour déboguer, on lève avec le status et le message reçu
    throw Exception('Erreur ${response.statusCode} : ${response.body}');
  }
}
