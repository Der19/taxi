
import 'dart:async';

import 'package:ddtransfer_test/Constants/app_constants.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page10.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page100.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/Details/detail_produit.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/Widgets/liste_produits.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/navigation_conf.dart';
import 'package:ddtransfer_test/Models/commande.dart';
import 'package:ddtransfer_test/Models/reduction.dart';
import 'package:ddtransfer_test/Models/taxiClient/colis.dart';
import 'package:ddtransfer_test/Models/taxiClient/livraison.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart' as loginBox;
import 'dart:convert';

import '../../../Models/produit.dart';
import '../../../Shared_Configs/shared_config.dart';
import 'package:image_picker/image_picker.dart';

class DetailColis extends StatefulWidget {
  // final Map<String, dynamic> order;

  int? coliId;
  final Colis? coli;
  final Livraison? livraison;

  Function(String)? onSend;

  DetailColis({super.key, this.coliId, this.coli, this.livraison, this.onSend});

  @override
  DetailColisState createState() => DetailColisState();
}

class DetailColisState extends State<DetailColis> {

  final TextEditingController scrollController = TextEditingController();
  final TextEditingController textController = TextEditingController();

  String? lastPosition;
  String? selectedPayment;
  String? commentaire;

  String? userType;

  List<Produit> produits = [];
  List<Commande> commandes = [];
  List<Colis> colis = [];
  List<Livraison> livraisons = [];

  Box? loginBox;
  Box? accountBox;

  StreamSubscription<Position>? _positionSubscription;

  final List<String> choixPayments = ['Cash', 'Wave', 'OM', 'Autre'];

  void onSend(String commentaire) {
    print("Commentaire reçu : $commentaire");

    // Exemple : ajouter dans ta livraison
    commentaire = commentaire;

    // ou envoyer vers l'API ici
  }


  final ImagePicker picker = ImagePicker(); // ✅ objet réutilisable
  XFile? selectedImage; // ✅ fichier choisi
  String? selectedFile;

  Future<void> _fetchColis() async {
    try {
      final box = Hive.box("account_data");
      // final token = box.get("token");
      final token = loginBox?.get("token", defaultValue: "");


      if (token == null) {
        print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
        return;
      }
      // print('token   $token');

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
          colis = data.map<Colis>((json) => Colis.fromJson(json)).toList();
        });
        print('colis apres fetch');
        print(colis.length);
      }
    } catch (e) {
      debugPrint("Erreur récupération colis: $e");
    }
  }


  Future<bool> assignLivreur({
    required int courseId,
    required String token,
  }) async {
    final url = Uri.parse(
      '${AppConstants.deliveryUrl}/colis/$courseId/assign-livreur/',
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data['detail'] ?? data['message'] ?? 'Erreur lors de l’assignation');
    }
  }

  void initState() {
    super.initState();
    // _fetchProduits();
    // _fetchColiss();
    initHive();
  }

  Future<void> initHive() async {
    await Hive.initFlutter(); // si Hive n'est pas initialisé globalement
    loginBox = await Hive.openBox("login_data");
    accountBox = await Hive.openBox("account_data");

    userType = accountBox?.get("userType"); // 👈 clé exacte à vérifier
    print(accountBox?.toMap());

    await _fetchColis();

    setState(() {}); // si nécessaire pour rafraîchir l'UI
  }

  Widget _buildCommandeSection(CommandeDetails cmd) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shopping_bag_outlined, color: Colors.blue, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Commande #${cmd.id}${cmd.boutiqueNom != null ? ' — ${cmd.boutiqueNom}' : ''}",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Segoe UI',
                    color: Colors.blue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...cmd.lignes.map((ligne) {
            final produit = ligne['produit'] ?? '—';
            final qte = ligne['quantite'] ?? 1;
            final total = (ligne['total'] ?? 0).toDouble();
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "· $produit × $qte",
                      style: const TextStyle(fontSize: 14, fontFamily: 'Segoe UI'),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    "${total.toStringAsFixed(0)} FCFA",
                    style: const TextStyle(fontSize: 13, color: Colors.black54, fontFamily: 'Segoe UI'),
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total commande :",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, fontFamily: 'Segoe UI'),
              ),
              Text(
                "${cmd.totalAmount.toStringAsFixed(0)} FCFA",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Colors.redAccent,
                  fontFamily: 'Segoe UI',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {

    final token = loginBox?.get("token", defaultValue: "");

    // final List produits = order["products"];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          // "Détails ${order["id"]}",
          "Détails ",
          style: const TextStyle(
              fontFamily: 'Segoe UI',
              color: Colors.white
          ),
        ),
        backgroundColor: Colors.redAccent,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      // body: (colis.isEmpty || livraisons.isEmpty)
      body: (colis.isEmpty)
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // On récupère la commande spécifique
            Builder(
              builder: (context) {

                final coli = colis.firstWhere((c) => c.id == widget.coliId,
                  orElse: () => Colis(
                    id: 0,
                    client: 0,
                    start: '',
                    end: '',
                    amount: 0.0,
                    state: ''
                  ),
                );

                final livraison = livraisons.firstWhere((l) => l.commandeId == widget.coliId,
                  orElse: () => Livraison(
                      id: 0,
                      livreur: 0,
                      livreurNom: '',
                      livreurTelephone: '',
                      choixPayment: '',
                      image: '',
                      position: '',
                      statut: '',
                  ),
                );

                // print( '     00000000000000   :       $livraison   ');

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Départ: ${coli.start}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: 'Segoe UI',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Arrivée: ${coli.end}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: 'Segoe UI',),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Montant : ${coli.amount} FCFA",
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Segoe UI',
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Text(
                        //   "Etat : ${livraison.statut} " ?? "En cours",
                        //   style: const TextStyle(fontSize: 16),
                        // ),

                        Text(
                          "Etat : ${livraison.statut ?? "En cours"}",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Segoe UI',
                            color: livraison.statut == "livree"
                                ? Colors.green[600]
                                : livraison.statut == "canceled"
                                ? Colors.red
                                : Colors.yellow, // pour "en_attente" ou autre
                          ),
                        ),

                        const SizedBox(height: 10),

                        if (coli.commandeDetails != null) ...[
                          const Divider(height: 24),
                          _buildCommandeSection(coli.commandeDetails!),
                          const SizedBox(height: 8),
                        ],

                        GestureDetector(
                          onTap : (){
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder:(_) => Page10(coliId: coli.id)),
                            );
                          },
                          child: Text(
                              "Voir sur la carte ...",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Segoe UI',
                                color: Colors.red, // pour "en_attente" ou autre
                              ),
                          ),
                        ),

                        const Divider(height: 25),

                        if (userType == "manager_colis")
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            backgroundColor: Color(0xffed3b49),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: ()
                          async {
                            try {
                              final success = await assignLivreur(
                                courseId: coli.id,
                                token: token,
                              );

                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Livreur assigné avec succès')),
                                );
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          },
                          child: const Text('Associer à un livreur',
                          style: TextStyle(color: Colors.white, fontSize: 18)),
                        )
                    ],
                    ),

                  ),


                );

              },
            ),
          ],
        ),

      ),
      // bottomNavigationBar: NavigationConf.buildBottomBar(context),

    );
  }
}