import 'dart:convert';

import 'package:ddtransfer_test/Interfaces/Pages/Navigation.dart';
import 'package:ddtransfer_test/Interfaces/Pages/commandes.dart';
import 'package:ddtransfer_test/Interfaces/Pages/details_colis1.dart';
import 'package:ddtransfer_test/Interfaces/Pages/login_page.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;

import '../../Constants/app_constants.dart';
import '../../Models/commande.dart';
import '../../Models/taxiClient/colis.dart';
import '../../Models/taxiClient/livraison.dart';
import '../../Shared_Configs/shared_config.dart';
import '../About/about.dart';
import '../profile/profile.dart';
import 'Page13.dart';
import 'package:flutter/material.dart';

import 'detail_commande.dart';
import 'details_colis.dart';

class Page12 extends StatefulWidget {

  final Colis? course;
  final Livraison? livraison;

  const Page12({super.key, this.course, this.livraison});

  @override
  State<Page12> createState() => Page12State();
}

class Page12State extends State<Page12> {

  List<Colis> colis = [];
  List<Commande> colis1 = [];

  List<Livraison> livraisons = [];
  Box? loginBox;
  Box? accountBox;

  bool isOnline = true;

  double calculerSommeMontants() {
    double total = 0;
    for (var coli in colis) {
      total += coli.amount;
    }
    debugPrint('    ####################    Somme total des colis  :   $total');
    return total;
  }


  void initState() {
    super.initState();
    initHive();
  }


  Future<void> initHive() async {
    await Hive.initFlutter(); // si Hive n'est pas initialisé globalement
    loginBox = await Hive.openBox("login_data");
    accountBox = await Hive.openBox("account_data");

    // Maintenant que Hive est prêt, on peut récupérer les courses
    await _fetchColis();

    await _fetchLivraisons();

    setState(() {});
  }


  Future<void> _fetchLivraisons() async {
    try {
      final box = Hive.box("account_data");
      // final token = box.get("token");
      final token = loginBox?.get("token", defaultValue: "");

      if (token == null) {
        print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
        return;
      }
      print('token   $token');

      final response = await http.get(
        Uri.parse("${AppConstants.deliveryUrl}/livraison/"),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          livraisons = data.map<Livraison>((json) => Livraison.fromJson(json)).toList();
        });
        print('  ########  livraisons apres fetch');
        print(livraisons.length);

      }
      else {
        debugPrint(' livraisonsnnon recuperees');
      }
    } catch (e) {
      debugPrint("Erreur récupération courses: $e");
    }
  }


  Future<void> _fetchColis() async {
    try {
      final token = loginBox?.get("token", defaultValue: "");
      if (token == null || token.isEmpty) {
        print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
        return;
      }
      final response = await http.get(
        Uri.parse("${AppConstants.deliveryUrl}/colis/"),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          colis = data
              .map<Colis>((json) => Colis.fromJson(json))
              .where((c) => c.state == "En cours")
              .toList();
        });
        print('colis apres fetch: ${colis.length}');
        debugPrint('Somme total des colis après fetch : ${calculerSommeMontants()}');
      } else {
        debugPrint('Erreur fetch colis: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("Erreur récupération colis: $e");
    }
  }


  Future<void> updateAvailability(bool isOnline) async {

    final token = loginBox?.get("token", defaultValue: "");
    if (token == null) {
      print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
      return;
    }

    final url = Uri.parse("${AppConstants.deliveryUrl}/driver/update-availability/");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Token $token", // token du livreur connecté
      },
      body: jsonEncode({
        "is_available": isOnline,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Erreur mise à jour disponibilité");
    }
  }


  @override
  Widget build(BuildContext context) {

    final total = calculerSommeMontants();

    final nombreColis = colis.length;


    return Scaffold(
      backgroundColor: const Color(0xfffff7f7),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              margin: const EdgeInsets.only(top: 20.0, left: 14.0),
              child: Row(
                children: [
                  // Cercle vert
                  Container(
                    width: 21.0,
                    height: 21.0,
                    margin: const EdgeInsets.only(left: 37.0),
                    decoration: BoxDecoration(
                      color: isOnline ? const Color(0xff00ff29) : Colors.red,
                      borderRadius: BorderRadius.circular(10.5),
                    ),
                  ),
                  const SizedBox(width: 10.0),

                  // Status en ligne
                GestureDetector(
                  onTap: () async{
                    final newStatus = !isOnline;
                    try{
                      await updateAvailability(newStatus);
                      setState(() {
                        isOnline = newStatus;
                      });
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Erreur serveur")),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                    decoration: BoxDecoration(
                      color: const Color(0xff040404),
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Text(
                      isOnline ? 'En ligne' : 'Hors ligne',
                      style: TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 15,
                        // color: Color(0xff6d6868),
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                  // Espace
                  Expanded(child: Container()),

                  Navigation.buildMenu(context),

                ],
              ),
            ),

            // Contenu principal
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(''),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  children: [
                    // Section stats
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 52.0, vertical: 20.0),
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: const Color(0xd1ffffff),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          // Priorité
                          Column(
                            children: [
                              Container(
                                width: 24.0,
                                height: 24.0,
                                margin: const EdgeInsets.only(bottom: 5.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Container(
                                      width: 2.2,
                                      height: 2.2,
                                      decoration: BoxDecoration(
                                        color: const Color(0xff37474f),
                                        borderRadius: BorderRadius.circular(1.1),
                                      ),
                                    ),
                                    Container(
                                      width: 2.2,
                                      height: 2.2,
                                      decoration: BoxDecoration(
                                        color: const Color(0xff37474f),
                                        borderRadius: BorderRadius.circular(1.1),
                                      ),
                                    ),
                                    Container(
                                      width: 2.2,
                                      height: 2.2,
                                      decoration: BoxDecoration(
                                        color: const Color(0xff37474f),
                                        borderRadius: BorderRadius.circular(1.1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Text(
                                'Priorité',
                                style: TextStyle(
                                  fontFamily: 'Segoe UI',
                                  fontSize: 11,
                                  color: Color(0xff6d6868),
                                ),
                              ),
                              const SizedBox(height: 5.0),
                              const Text(
                                '+001',
                                style: TextStyle(
                                  fontFamily: 'Segoe UI',
                                  fontSize: 17,
                                  color: Color(0xff6d6868),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),

                          // Séparateur
                          Container(
                            width: 1.0,
                            height: 27.0,
                            color: const Color(0xff707070).withOpacity(0.5),
                          ),

                          // Colis
                          Column(
                            children: [
                              Container(
                                width: 26.0,
                                height: 28.0,
                                margin: const EdgeInsets.only(bottom: 5.0),
                                child: Icon(Icons.swap_horiz, size: 24.0, color: const Color(0xff6d6868)),
                              ),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '$nombreColis ',
                                      style: const TextStyle(
                                        fontFamily: 'Segoe UI',
                                        fontSize: 20,
                                        color: Colors.red,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: 'Colis',
                                      style: TextStyle(
                                        fontFamily: 'Segoe UI',
                                        fontSize: 16,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5.0),
                              Text(
                                '$total FCFA',
                                style: const TextStyle(
                                  fontFamily: 'Segoe UI',
                                  fontSize: 17,
                                  color: Color(0xff6d6868),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Section coli en cours
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(right: 0.0, top: 16.0),
                        decoration: BoxDecoration(
                          color: const Color(0xffebebeb),
                          borderRadius: BorderRadius.circular(14.0),
                        ),
                        child: bodyContent(), // 👈 la liste ici
                      ),
                    ),

                  ],
                ),
              ),
            ),
            // Navigation bar
            Navigation.buildBottomBar(context),
          ],
        ),
      ),
    );
  }



  Future<void> _prendreEnCharge(int coliId) async {
    final token = loginBox?.get("token", defaultValue: "");
    if (token == null || token.isEmpty) return;

    try {
      final response = await http.put(
        Uri.parse("${AppConstants.deliveryUrl}/colis/$coliId/"),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({"state": "Assignée"}),
      );

      if (response.statusCode == 200) {
        setState(() {
          colis.removeWhere((c) => c.id == coliId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Course prise en charge"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur lors de la prise en charge")),
        );
      }
    } catch (e) {
      debugPrint("Erreur prise en charge: $e");
    }
  }

  Future<void> _refresh() async {
    await _fetchColis();
    await _fetchLivraisons();
  }

  Widget bodyContent() {
    final coursesDisponibles = colis.where((c) => c.state == "En cours").toList().reversed.toList();

    if (coursesDisponibles.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          children: const [
            SizedBox(height: 80),
            Center(
              child: Text(
                'Aucune course disponible',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: coursesDisponibles.length,
        itemBuilder: (context, index) {
          return coliItem(coursesDisponibles[index]);
        },
      ),
    );
  }

  Future<Map<String, String>> _fetchClientInfo(int clientId) async {
    final token = loginBox?.get("token", defaultValue: "");
    try {
      final response = await http.get(
        Uri.parse("${AppConstants.serverUrl1}/ddecommerce/user/$clientId/"),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final firstName = data['first_name'] ?? '';
        final lastName = data['last_name'] ?? '';
        final phone = data['phone_number'] ?? '';
        return {
          'name': '$firstName $lastName'.trim(),
          'phone': phone,
        };
      }
    } catch (e) {
      debugPrint("Erreur fetch client: $e");
    }
    return {'name': '', 'phone': ''};
  }

  void _showDetailBottomSheet(BuildContext context, Colis coli) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ColiDetailSheet(
        coli: coli,
        fetchClientInfo: () => _fetchClientInfo(coli.client),
        onConfirm: () async {
          Navigator.pop(context);
          await _prendreEnCharge(coli.id);
        },
      ),
    );
  }

  Widget coliItem(Colis coli) {
    final cmd = coli.commandeDetails;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Course #${coli.id}",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    if (cmd != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "Écom · ${cmd.nbArticles} art.",
                          style: const TextStyle(fontSize: 11, color: Colors.blue, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  "${coli.start} → ${coli.end}",
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (cmd?.boutiqueNom != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    cmd!.boutiqueNom!,
                    style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  "${coli.amount.toStringAsFixed(0)} FCFA",
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () => _showDetailBottomSheet(context, coli),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: const Text("Prendre\nen charge", textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}


class _ColiDetailSheet extends StatefulWidget {
  final Colis coli;
  final Future<Map<String, String>> Function() fetchClientInfo;
  final Future<void> Function() onConfirm;

  const _ColiDetailSheet({
    required this.coli,
    required this.fetchClientInfo,
    required this.onConfirm,
  });

  @override
  State<_ColiDetailSheet> createState() => _ColiDetailSheetState();
}

class _ColiDetailSheetState extends State<_ColiDetailSheet> {
  String clientName = '';
  String clientPhone = '';
  bool isLoading = true;
  bool isConfirming = false;

  @override
  void initState() {
    super.initState();
    _loadClientInfo();
  }

  Future<void> _loadClientInfo() async {
    final info = await widget.fetchClientInfo();
    if (mounted) {
      setState(() {
        clientName = info['name'] ?? '';
        clientPhone = info['phone'] ?? '';
        isLoading = false;
      });
    }
  }

  Widget _buildCommandeSection(CommandeDetails cmd) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.shopping_bag_outlined, color: Colors.blue, size: 18),
            const SizedBox(width: 8),
            Text(
              "Commande #${cmd.id}${cmd.boutiqueNom != null ? ' — ${cmd.boutiqueNom}' : ''}",
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...cmd.lignes.map((ligne) {
          final produit = ligne['produit'] ?? '—';
          final qte = ligne['quantite'] ?? 1;
          final total = (ligne['total'] ?? 0).toDouble();
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "· $produit × $qte",
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  "${total.toStringAsFixed(0)} FCFA",
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Total commande :", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(
              "${cmd.totalAmount.toStringAsFixed(0)} FCFA",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.red),
            ),
          ],
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.redAccent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 2),
                Text(value.isNotEmpty ? value : '—',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coli = widget.coli;
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Course #${coli.id}",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Divider(height: 24),
          if (isLoading)
            const Center(child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: CircularProgressIndicator(),
            ))
          else ...[
            _infoRow(Icons.person, "Client", clientName.isNotEmpty ? clientName : "Client #${coli.client}"),
            _infoRow(Icons.phone, "Téléphone", clientPhone),
          ],
          _infoRow(Icons.location_on, "Départ", coli.start),
          _infoRow(Icons.flag, "Arrivée", coli.end ?? '—'),
          _infoRow(Icons.payments, "Montant", "${coli.amount.toStringAsFixed(0)} FCFA"),
          if (coli.commandeDetails != null) ...[
            const Divider(height: 24),
            _buildCommandeSection(coli.commandeDetails!),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: isConfirming ? null : () async {
                setState(() => isConfirming = true);
                await widget.onConfirm();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: isConfirming
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Confirmer — Prendre en charge",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

