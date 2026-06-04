import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Shared_Configs/shared_config.dart';

class AutoTradingScreen extends StatefulWidget {
  final String token;
  final List<String> tickers;

  const AutoTradingScreen({
    required this.token,
    required this.tickers,
    super.key,
  });

  @override
  _AutoTradingScreenState createState() => _AutoTradingScreenState();
}

class _AutoTradingScreenState extends State<AutoTradingScreen> {
  bool _isLoading = false;
  String? _responseMessage;
  Color _responseColor = Colors.green;
  List<String> _selectedTickers = [];

  @override
  void initState() {
    super.initState();
    _selectedTickers = List.from(widget.tickers);
  }

  Future<void> _triggerAutoTrading() async {
    if (_selectedTickers.isEmpty) {
      setState(() {
        _responseMessage = "❌ Veuillez sélectionner au moins un ticker";
        _responseColor = Colors.orange;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _responseMessage = null;
    });

    try {
      final url = Uri.parse(ApiEndpoints.alpacaTrade());
      final headers = {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${widget.token}",
      };
      final body = jsonEncode({
        "mode": "balanced",
        "tickers": _selectedTickers,
        "timestamp": DateTime.now().toIso8601String(),
      });

      final response = await http.post(url, headers: headers, body: body)
          .timeout(const Duration(seconds: 30));

      final responseData = jsonDecode(utf8.decode(response.bodyBytes));

      setState(() {
        if (response.statusCode == 200) {
          _responseMessage = "✅ Trading réussi pour ${_selectedTickers.join(', ')}: ${responseData['message']}";
          _responseColor = Colors.green;
        } else {
          _responseMessage = "❌ Erreur ${response.statusCode}: ${responseData['error'] ?? response.body}";
          _responseColor = Colors.red;
        }
      });
    } on http.ClientException catch (e) {
      setState(() {
        _responseMessage = "❌ Erreur réseau: ${e.message}";
        _responseColor = Colors.orange;
      });
    } on TimeoutException {
      setState(() {
        _responseMessage = "⌛ Timeout: Le serveur ne répond pas";
        _responseColor = Colors.orange;
      });
    } on FormatException {
      setState(() {
        _responseMessage = "❌ Format de réponse invalide";
        _responseColor = Colors.red;
      });
    } catch (e) {
      setState(() {
        _responseMessage = "❌ Erreur inattendue: ${e.toString()}";
        _responseColor = Colors.red;
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _toggleTicker(String ticker) {
    setState(() {
      if (_selectedTickers.contains(ticker)) {
        _selectedTickers.remove(ticker);
      } else {
        _selectedTickers.add(ticker);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Trading Automatique"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Text(
                      "Lancer le trading automatique via l'IA",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Tickers sélectionnés:",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Wrap(
                          spacing: 8,
                          children: widget.tickers.map((ticker) {
                            final isSelected = _selectedTickers.contains(ticker);
                            return FilterChip(
                              label: Text(ticker),
                              selected: isSelected,
                              onSelected: (_) => _toggleTicker(ticker),
                              selectedColor: Colors.blue[100],
                              checkmarkColor: Colors.blue,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (_responseMessage != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          _responseMessage!,
                          style: TextStyle(
                            fontSize: 16,
                            color: _responseColor,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                icon: const Icon(Icons.rocket_launch),
                label: const Text("LANCER TRADING AUTO"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: _triggerAutoTrading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
