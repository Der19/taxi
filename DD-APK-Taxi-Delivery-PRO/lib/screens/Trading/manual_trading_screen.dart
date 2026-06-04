import 'dart:async';
import 'package:ddtransfer_test/screens/Trading/portfolio_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../Shared_Configs/shared_config.dart';

class ManualTradingScreen extends StatefulWidget {
  final String token;

  const ManualTradingScreen({required this.token, super.key});

  @override
  State<ManualTradingScreen> createState() => _ManualTradingScreenState();
}

class _ManualTradingScreenState extends State<ManualTradingScreen> {
  final _formKey = GlobalKey<FormState>();
  String _symbol = "";
  int _quantity = 1;
  String _action = "buy";
  bool _isLoading = false;
  String? _responseMessage;
  Color _responseColor = Colors.blue;
  Future<void> _executeTrade() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _responseMessage = null;
    });

    try {
      final endpoint = ApiEndpoints.executeTrade();
      debugPrint("📡 Tentative de connexion à: $endpoint"); // Utilisez debugPrint en prod

      final url = Uri.parse(endpoint);
      if (!url.isAbsolute) { // Vérification supplémentaire de l'URL
        throw Exception("URL malformée: $endpoint");
      }

      final headers = {
        "Content-Type": "application/json",
        "Authorization": "Token ${widget.token}", // Vérifiez bien que c'est "Token" et non "Bearer"
      };

      final body = jsonEncode({
        "symbol": _symbol.trim().toUpperCase(),
        "quantity": _quantity,
        "side": _action,
        "type": "market",
        "time_in_force": "gtc",
        "timestamp": DateTime.now().toIso8601String(),
      });

      debugPrint("📦 Payload envoyé: $body"); // Log du body

      final response = await http.post(
        url,
        headers: headers,
        body: body,
      ).timeout(const Duration(seconds: 30));

      debugPrint("🔔 Réponse reçue: ${response.statusCode}");
      debugPrint("🔔 Body: ${utf8.decode(response.bodyBytes)}");


      // Traitement de la réponse
      final responseData = jsonDecode(utf8.decode(response.bodyBytes));

      setState(() {
        if (response.statusCode == 200) {
          _responseMessage = "✅ Trade exécuté: ${responseData['message'] ?? 'Succès'}";
          _responseColor = Colors.green;
          _formKey.currentState?.reset();
          _quantity = 1;
        } else if (response.statusCode == 404) {
          _responseMessage = "⚠️ Endpoint non trouvé. Vérifiez la configuration serveur.";
          _responseColor = Colors.orange;
        } else {
          _responseMessage = "❌ Erreur ${response.statusCode}: ${responseData['error'] ?? response.body}";
          _responseColor = Colors.red;
        }
      });

    } on http.ClientException catch (e) {
      debugPrint("🌐 Erreur réseau: ${e.message}");
      setState(() {
        _responseMessage = "❌ Problème de connexion: ${e.message}";
        _responseColor = Colors.orange;
      });
    } on TimeoutException {
      debugPrint("⏱️ Timeout serveur");
      setState(() {
        _responseMessage = "⌛ Le serveur ne répond pas - Timeout atteint";
        _responseColor = Colors.orange;
      });
    } on FormatException catch (e) {
      debugPrint("📄 Erreur de format: $e");
      setState(() {
        _responseMessage = "❌ Format de réponse invalide";
        _responseColor = Colors.red;
      });
    } catch (e) {
      debugPrint("💥 Erreur inattendue: $e");
      setState(() {
        _responseMessage = "❌ Erreur technique: ${e.toString()}";
        _responseColor = Colors.red;
      });
    } finally {
      if (mounted) { // Vérification importante pour éviter setState après dispose
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Trading Manuel"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Symbol input
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Symbole (ex: AAPL)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.currency_exchange), // Changed from Icons.symbol
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Veuillez entrer un symbole";
                  }
                  if (value.length > 5 || !value.contains(RegExp(r'^[A-Za-z]+$'))) {
                    return "Symbole invalide";
                  }
                  return null;
                },
                onChanged: (value) => _symbol = value,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 16),

              // Quantity input
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Quantité",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                initialValue: "1",
                validator: (value) {
                  final qty = int.tryParse(value ?? '');
                  if (qty == null || qty <= 0) {
                    return "Quantité invalide (min 1)";
                  }
                  if (qty > 1000) {
                    return "Quantité maximale: 1000";
                  }
                  return null;
                },
                onChanged: (value) => _quantity = int.tryParse(value) ?? 1,
              ),
              const SizedBox(height: 16),

              // Action selector
              DropdownButtonFormField<String>(
                value: _action,
                items: [
                  DropdownMenuItem(
                    value: "buy",
                    child: Row(
                      children: const [
                        Icon(Icons.arrow_circle_up, color: Colors.green),
                        SizedBox(width: 8),
                        Text("ACHAT"),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: "sell",
                    child: Row(
                      children: const [
                        Icon(Icons.arrow_circle_down, color: Colors.red),
                        SizedBox(width: 8),
                        Text("VENTE"),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _action = value ?? "buy"),
                decoration: const InputDecoration(
                  labelText: "Action",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // Submit button
              ElevatedButton.icon(
                icon: _isLoading
                    ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.trending_up),
                label: const Text("EXÉCUTER LE TRADE"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _isLoading ? null : _executeTrade,
              ),
              const SizedBox(height: 24),

// Response message + bouton vers le portefeuille
              if (_responseMessage != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _responseColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _responseColor),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _responseColor == Colors.green
                                ? Icons.check_circle
                                : Icons.error,
                            color: _responseColor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _responseMessage!,
                              style: TextStyle(color: _responseColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Si succès, on propose d’aller voir le portefeuille
                    if (_responseColor == Colors.green)
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.account_balance_wallet),
                          label: const Text("Voir mon portefeuille"),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                          ),
                          onPressed: () {
                            // Remplacez PortfolioScreen par votre widget de portefeuille
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PortfolioScreen(token: widget.token),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),

            ],
          ),
        ),
      ),
    );
  }
}
