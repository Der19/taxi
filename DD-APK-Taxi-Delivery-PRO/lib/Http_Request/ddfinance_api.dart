import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../Shared_Configs/shared_config.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DDFinanceApi {
  static final Logger _logger = Logger();

  static Map<String, String> getHeaders() {
    final token = Hive.box("account_data").get("token");
    if (token == null || token.isEmpty) {
      throw Exception("Token manquant pour l'authentification.");
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',  // 🔥 JWT ou Token Knox selon DDFinance
    };
  }

  /// 🚀 Trading Automatique
  static Future<Map<String, dynamic>> lancerTradingAutomatique() async {
    final url = "${SharedConfig.BASE_URL}alpaca-trade/";
    try {
      final response = await http.post(Uri.parse(url), headers: getHeaders());
      _logger.i("Trading Automatique - Response: ${response.statusCode} ${response.body}");
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Erreur DDFinance: ${response.statusCode}");
      }
    } catch (e) {
      _logger.e("Erreur Trading Automatique: $e");
      throw Exception("Erreur Trading Automatique: $e");
    }
  }

  /// 🛒 Trading Manuel
  static Future<Map<String, dynamic>> lancerTradingManuel({
    required String symbol,
    required String side,
    required int quantity,
  }) async {
    final url = "${SharedConfig.BASE_URL}execute-trade/";
    final body = jsonEncode({
      'symbol': symbol,
      'side': side,
      'quantity': quantity,
    });

    try {
      final response = await http.post(Uri.parse(url), headers: getHeaders(), body: body);
      _logger.i("Trading Manuel - Response: ${response.statusCode} ${response.body}");
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Erreur DDFinance Manuel: ${response.statusCode}");
      }
    } catch (e) {
      _logger.e("Erreur Trading Manuel: $e");
      throw Exception("Erreur Trading Manuel: $e");
    }
  }
}
