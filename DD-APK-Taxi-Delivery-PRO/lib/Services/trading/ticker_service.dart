// lib/services/trading/ticker_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../Shared_Configs/shared_config.dart';

class TickerService {
  Future<List<dynamic>> fetchAllTickers(String token) async {
    final uri = Uri.parse(ApiEndpoints.tickers());
    final resp = await http.get(
      uri,
      headers: {'Authorization': 'Token $token'},
    );
    if (resp.statusCode == 200) {
      return json.decode(resp.body) as List<dynamic>;
    } else {
      throw Exception('Erreur chargement tickers : ${resp.statusCode}');
    }
  }
}
