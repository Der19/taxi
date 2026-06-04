import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;

import 'Navigation.dart';

class CommandesMadjindo extends StatefulWidget {
  const CommandesMadjindo({super.key});

  @override
  State<CommandesMadjindo> createState() => _CommandesMadjindoState();
}

class _CommandesMadjindoState extends State<CommandesMadjindo> {
  static const String _baseUrl = "http://127.0.0.1:8080/madjindo-api";

  List<dynamic> _commandes = [];
  bool _loading = false;
  bool _loginLoading = false;
  String? _madjindoToken;
  Box? _box;

  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _garderSession = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    _box = await Hive.openBox("madjindo_data");
    _madjindoToken = _box?.get("madjindo_token");
    if (_madjindoToken != null) {
      await _fetchCommandes();
    } else {
      if (mounted) setState(() {});
    }
  }

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (email.isEmpty || pass.isEmpty) return;

    setState(() => _loginLoading = true);
    try {
      final resp = await http.post(
        Uri.parse("$_baseUrl/api/login"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'login': email, 'password': pass}),
      );
      if (resp.statusCode == 200) {
        final token = jsonDecode(resp.body)['id_token'];
        final userResp = await http.get(
          Uri.parse("$_baseUrl/api/utilisateur-connecte"),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
        if (userResp.statusCode == 200) {
          final user = jsonDecode(userResp.body);
          final profils = (user['profilUtilisateurs'] as List? ?? []);
          final isChauffeur = profils.any((p) {
            final nom = (p['profil']?['nom'] ?? '').toString().toLowerCase();
            return nom.contains('chauffeur');
          });
          if (isChauffeur) {
            _madjindoToken = token;
            await _box?.put("madjindo_token", token);
            await _box?.put("madjindo_session_active", _garderSession);
            await _fetchCommandes();
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Accès réservé aux livreurs Madjindo"),
                  backgroundColor: Colors.orange,
                  duration: Duration(seconds: 4),
                ),
              );
            }
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Email ou mot de passe incorrect"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Erreur login Madjindo: $e");
    } finally {
      if (mounted) setState(() => _loginLoading = false);
    }
  }

  Future<void> _fetchCommandes() async {
    if (mounted) setState(() => _loading = true);
    try {
      final resp = await http.get(
        Uri.parse("$_baseUrl/api/liste-commandes-boutiques-pagination/false/false?page=1"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_madjindoToken',
        },
      );
      if (resp.statusCode == 200) {
        if (mounted) setState(() => _commandes = jsonDecode(resp.body));
      } else if (resp.statusCode == 401) {
        await _box?.delete("madjindo_token");
        if (mounted) setState(() { _madjindoToken = null; _commandes = []; });
      }
    } catch (e) {
      debugPrint("Erreur fetch commandes Madjindo: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _livrerCommande(Map<String, dynamic> cmd) async {
    final id = cmd['id'] ?? 0;
    final boutique = cmd['boutique'];
    final boutiqueId = boutique is Map ? boutique['id'] : null;
    final details = (cmd['detailCommandeBoutiques'] as List? ?? []).cast<Map<String, dynamic>>();

    final distDetails = details.map((d) {
      final cat = d['categorie'];
      return {
        'quantite': d['quantite'] ?? 0,
        'prix': d['prix'] ?? 0,
        'categorie': cat is Map ? {'id': cat['id']} : null,
      };
    }).toList();

    final qte = details.fold<int>(0, (s, d) => s + ((d['quantite'] as num?)?.toInt() ?? 0));

    final body = {
      'boutique': boutique is Map ? boutique : {'id': boutiqueId},
      'commandeBoutique': {'id': id},
      'modePaiement': cmd['modePaiement'] ?? 'Livraison',
      'quantitelivre': qte,
      'detailsDistributions': distDetails,
    };

    try {
      debugPrint("[LIVRER] POST $_baseUrl/api/ajouter-fiche-distribution cmd=$id");
      final resp = await http.post(
        Uri.parse("$_baseUrl/api/ajouter-fiche-distribution"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_madjindoToken',
        },
        body: jsonEncode(body),
      );
      debugPrint("[LIVRER] status=${resp.statusCode} body=${resp.body}");
      if (!mounted) return;
      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Commande livrée avec succès !"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        await _fetchCommandes();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur ${resp.statusCode} : ${resp.body}"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      debugPrint("[LIVRER] Exception: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur réseau : $e"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  void _confirmerLivraison(Map<String, dynamic> cmd) {
    final id = cmd['id'] ?? 0;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la livraison'),
        content: Text('Confirmer la livraison de la commande N° $id ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _livrerCommande(cmd);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  void _deconnecter() async {
    await _box?.delete("madjindo_token");
    if (mounted) setState(() { _madjindoToken = null; _commandes = []; });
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
                  if (_madjindoToken != null) ...[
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
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _deconnecter,
                      child: const Icon(Icons.logout, color: Colors.grey, size: 20),
                    ),
                  ],
                ],
              ),
            ),

            if (_madjindoToken == null)
              Expanded(child: _buildLoginForm())
            else ...[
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
                        '${_commandes.length} commande(s) à livrer',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(child: _buildBody()),
            ],

            Navigation.buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 40),
          const Icon(Icons.store_rounded, size: 56, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            'Connexion Madjindo',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Connectez-vous avec votre compte livreur Madjindo',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _passCtrl,
            obscureText: _obscurePass,
            decoration: InputDecoration(
              labelText: 'Mot de passe',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obscurePass ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscurePass = !_obscurePass),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
            onSubmitted: (_) => _login(),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Checkbox(
                value: _garderSession,
                activeColor: Colors.red,
                onChanged: (v) => setState(() => _garderSession = v ?? false),
              ),
              const Text(
                'Garder la session active',
                style: TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _loginLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: _loginLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      'Se connecter',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _commandes.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: Colors.red));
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
    final id = cmd['id'] ?? 0;
    final montant = (cmd['montant'] ?? 0.0).toDouble();
    final date = (cmd['date'] ?? '').toString();
    final dateLivraison = (cmd['dateLivraison'] ?? '').toString();
    final boutique = cmd['boutique'];
    final boutiqueName = boutique is Map
        ? (boutique['boutique'] ?? boutique['nom'] ?? '—')
        : '—';
    final details = (cmd['detailCommandeBoutiques'] as List? ?? [])
        .cast<Map<String, dynamic>>();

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
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.local_shipping_outlined,
                  color: Colors.orange,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Commande N° $id',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      boutiqueName,
                      style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 10, color: Colors.grey),
                        const SizedBox(width: 3),
                        Text(
                          date.length >= 10 ? date.substring(0, 10) : date,
                          style: const TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                        if (dateLivraison.length >= 10) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.local_shipping, size: 10, color: Colors.blueGrey),
                          const SizedBox(width: 3),
                          Text(
                            dateLivraison.substring(0, 10),
                            style: const TextStyle(color: Colors.blueGrey, fontSize: 11),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                '${montant.toStringAsFixed(0)}\nFCFA',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
            ],
          ),
          if (details.isNotEmpty) ...[
            const Divider(height: 10, thickness: 0.5),
            ...details.map((d) => _produitLigne(d)),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _confirmerLivraison(cmd),
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text('Livrer', style: TextStyle(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _produitLigne(Map<String, dynamic> detail) {
    final categorie = detail['categorie'];
    final nom = categorie is Map
        ? (categorie['categorie'] ?? categorie['reference'] ?? '—')
        : '—';
    final qte = detail['quantite'] ?? 0;
    final prix = (detail['prix'] ?? 0.0).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          const Icon(Icons.fiber_manual_record, size: 6, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text(nom, style: const TextStyle(fontSize: 12, color: Colors.black87)),
          ),
          Text(
            '× $qte',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54),
          ),
          const SizedBox(width: 8),
          Text(
            '${(prix * qte).toStringAsFixed(0)} F',
            style: const TextStyle(fontSize: 12, color: Colors.red),
          ),
        ],
      ),
    );
  }
}
