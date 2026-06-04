import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

class CommandesMadjindo extends StatefulWidget {
  const CommandesMadjindo({super.key});

  @override
  State<CommandesMadjindo> createState() => _CommandesMadjindoState();
}

class _CommandesMadjindoState extends State<CommandesMadjindo> {
  static const String _baseUrl = "http://192.168.1.109:8080";
  static const String _logTag = "[COMMANDES_MADJINDO]";

  List<dynamic> _commandes = [];
  bool _loading = true;
  String? _token;
  Box? _box;
  String _debugMessage = "";

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _addLog(String msg) {
    debugPrint("$_logTag $msg");
    if (mounted) {
      setState(() => _debugMessage = "$_debugMessage\n$msg");
    }
  }

  Future<void> _init() async {
    try {
      _addLog("🔄 Initialisation...");
      _box = await Hive.openBox("madjindo_data");
      _token = _box?.get("token");
      _addLog("📦 Token trouvé: ${_token != null ? '✓ Oui' : '✗ Non'}");
      
      if (_token != null) {
        _addLog("🔐 Token stocké détecté, récupération directe...");
        await _fetchCommandes();
      } else {
        _addLog("🔐 Pas de token, authentification requise...");
        await _autoLogin();
      }
    } catch (e) {
      _addLog("❌ Erreur init: $e");
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _autoLogin() async {
    try {
      _addLog("🔐 Tentative de connexion...");
      _addLog("📝 Email: chauffeur1@madjindo.com");
      
      final url = Uri.parse("$_baseUrl/api/login");
      _addLog("📡 URL: $url");
      
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'login': 'chauffeur1@madjindo.com',
          'password': 'Admin@123'
        }),
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        _addLog("⏱️ TIMEOUT après 10s");
        throw TimeoutException("Login timeout");
      });

      _addLog("📥 Réponse login: HTTP ${resp.statusCode}");
      
      if (resp.statusCode == 200) {
        try {
          final body = jsonDecode(resp.body);
          _token = body['id_token'] ?? body['token'] ?? body['access_token'];
          
          if (_token != null) {
            _addLog("✓ Token reçu: ${_token!.substring(0, 20)}...");
            await _box?.put("token", _token);
            await _fetchCommandes();
          } else {
            _addLog("❌ Pas de token dans la réponse. Keys: ${body.keys.toList()}");
            _addLog("📋 Body complet: $body");
            if (mounted) setState(() => _loading = false);
          }
        } catch (e) {
          _addLog("❌ Erreur parsing token: $e");
          _addLog("📋 Body: ${resp.body}");
          if (mounted) setState(() => _loading = false);
        }
      } else {
        _addLog("❌ Login échoué: HTTP ${resp.statusCode}");
        _addLog("📋 Erreur: ${resp.body}");
        if (mounted) setState(() => _loading = false);
      }
    } catch (e) {
      _addLog("❌ Exception login: $e");
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _fetchCommandes() async {
    if (mounted) setState(() => _loading = true);
    try {
      _addLog("\n📥 FETCH COMMANDES");
      _addLog("🔐 Token: ${_token?.substring(0, 20)}...");
      
      final url = Uri.parse(
        "$_baseUrl/api/liste-commandes-boutiques-pagination?page=1"
      );
      _addLog("📡 URL: $url");

      final resp = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        _addLog("⏱️ TIMEOUT après 10s");
        throw TimeoutException("Fetch timeout");
      });

      _addLog("📥 HTTP ${resp.statusCode}");

      if (resp.statusCode == 200) {
        try {
          final data = jsonDecode(resp.body);
          _addLog("✓ Réponse reçue");
          _addLog("📊 Type: ${data.runtimeType}");
          
          if (data is List) {
            _addLog("📋 Liste de ${data.length} commandes");
            if (mounted) setState(() => _commandes = data);
          } else if (data is Map) {
            _addLog("📦 Map reçue. Keys: ${data.keys.toList()}");
            // Essayer différentes clés possibles
            List? content = data['content'] ?? data['data'] ?? data['commandes'];
            if (content is List) {
              _addLog("📋 ${content.length} commandes trouvées dans 'content'");
              if (mounted) setState(() => _commandes = content);
            } else {
              _addLog("⚠️ Pas de liste trouvée. Affichage de la map entière");
              if (mounted) setState(() => _commandes = [data]);
            }
          }
        } catch (e) {
          _addLog("❌ JSON parsing: $e");
          _addLog("📋 Body: ${resp.body}");
        }
      } else if (resp.statusCode == 401) {
        _addLog("🔴 Unauthorized (401)");
        await _box?.delete("token");
        _token = null;
        await _autoLogin();
      } else if (resp.statusCode == 403) {
        _addLog("🔴 Forbidden (403) - Permissions insuffisantes");
        _addLog("📋 Response: ${resp.body}");
      } else {
        _addLog("❌ HTTP ${resp.statusCode}");
        _addLog("📋 Body: ${resp.body}");
      }
    } catch (e) {
      _addLog("❌ Exception fetch: $e");
      _addLog("🔍 Stack: ${StackTrace.current}");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffff7f7),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Commandes Madjindo',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Segoe UI',
                    ),
                  ),
                  const Spacer(),
                  if (_loading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red),
                    )
                  else
                    GestureDetector(
                      onTap: _fetchCommandes,
                      child: const Icon(Icons.refresh, color: Colors.red),
                    ),
                ],
              ),
            ),

            // Logs Debug
            if (_debugMessage.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _debugMessage,
                    style: const TextStyle(
                      fontSize: 11,
                      fontFamily: 'Courier New',
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),

            // Badge nombre de commandes
            if (_commandes.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.receipt_long, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${_commandes.length} commande(s) émise(s)',
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

            // Liste
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _commandes.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.red),
      );
    }

    if (_commandes.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchCommandes,
        child: ListView(children: const [
          SizedBox(height: 80),
          Center(
            child: Text(
              'Aucune commande disponible',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ),
        ]),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchCommandes,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        itemCount: _commandes.length,
        itemBuilder: (ctx, i) => _commandeCard(_commandes[i]),
      ),
    );
  }

  Widget _commandeCard(Map<String, dynamic> cmd) {
    final id = cmd['id'] ?? '—';
    final code = cmd['code'] ?? cmd['Code'] ?? '—';
    final montant = (cmd['montant'] ?? cmd['amount'] ?? 0.0);
    final etat = cmd['etat'] ?? cmd['status'] ?? '—';
    final date = (cmd['date'] ?? cmd['createdAt'] ?? '—').toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.12),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                code.toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: etat == true || etat == 1
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  etat == true || etat == 1 ? 'Livrée' : 'En attente',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: etat == true || etat == 1
                        ? Colors.green.shade700
                        : Colors.orange.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Montant: $montant F CFA',
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
          const SizedBox(height: 4),
          Text(
            'Date: ${date.substring(0, 10)}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
