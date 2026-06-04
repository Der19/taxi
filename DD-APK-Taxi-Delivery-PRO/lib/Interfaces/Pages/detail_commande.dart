
// import 'package:ddtransfer_test/Interfaces/Ecommerce/Details/detail_produit.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/Widgets/liste_produits.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/navigation_conf.dart';
import 'package:ddtransfer_test/Models/commande.dart';
import 'package:ddtransfer_test/Models/reduction.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart' as loginBox;
import 'dart:convert';

import '../../../Models/produit.dart';
import '../../../Shared_Configs/shared_config.dart';
import '../../../Constants/app_constants.dart';


class DetailCommande extends StatefulWidget {
  // final Map<String, dynamic> order;

  int? commandeId;
  final Commande? commande;

  DetailCommande({super.key, this.commandeId, this.commande});

  @override
  DetailCommandeState createState() => DetailCommandeState();
}

class DetailCommandeState extends State<DetailCommande> {

  List<Produit> produits = [];

  List<Commande> commandes = [];

  List<Reduction> reductions = [];


  late Box loginBox;
  late Box accountBox;


  Future<void> _fetchProduits() async {
    try {
      final response = await http.get(
          Uri.parse("${SharedConfig.BASE_URL}ddecommerce/produits/"));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          produits = data.map<Produit>((json) => Produit.fromJson(json)).toList();
        });
        print('produits apres fetch');
        print(produits.length);

      }
    } catch (e) {
      debugPrint("Erreur récupération produits: $e");
    }
  }


  Future<void> _fetchCommandes() async {
    try {

      final box = Hive.box("account_data");
      final token = box.get("token");

      if (token == null) {
        print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
        return;
      }
      print('token   $token');

      final response = await http.get(
        Uri.parse("${SharedConfig.BASE_URL}ddecommerce/commandes/"),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          commandes = data.map<Commande>((json) => Commande.fromJson(json)).toList();
        });
        print('commandes apres fetch');
        print(commandes.length);

      }
    } catch (e) {
      debugPrint("Erreur récupération commandes: $e");
    }
  }


  void initState() {
    super.initState();
    _fetchProduits();
    _fetchCommandes();
    initHive();
  }


  Future<void> initHive() async {
    await Hive.initFlutter(); // si Hive n'est pas initialisé globalement
    loginBox = await Hive.openBox("login_data");
    accountBox = await Hive.openBox("account_data");
    setState(() {}); // si nécessaire pour rafraîchir l'UI
  }


  // Future<void> updateStatus({
  //   required BuildContext context,
  //   required String token,   // token JWT du livreur
  //   required int commandeId,
  //   required String newStatus, // "livree" ou "canceled"
  // }) async {
  //   final url = Uri.parse("https://ton-domaine.com/api/commandes/$commandeId/set-status/");
  //
  //   try {
  //     final response = await http.post(
  //       url,
  //       headers: {
  //         "Authorization": "Bearer $token",
  //         "Content-Type": "application/json",
  //       },
  //       body: jsonEncode({"status": newStatus}),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       // ✅ Succès
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text("Commande mise à jour : $newStatus"),
  //           backgroundColor: Colors.green,
  //         ),
  //       );
  //     } else {
  //       // ❌ Erreur
  //       final data = jsonDecode(response.body);
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text("Erreur: ${data['detail'] ?? 'Impossible de mettre à jour'}"),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text("Erreur réseau : $e"),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   }

  // Fonction pour changer le statut localement
  void changerStatus(int commandeId, String nouveauStatus, String token) async {

    // Loader
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    bool ok = await createLivraison(
      commandeId: commandeId,
      status: nouveauStatus,
      token: token,
    );

    Navigator.pop(context); // ferme loader

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Livraison enregistrée avec succès !")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de la mise à jour.")),
      );
    }

    setState(() {
      for (var commande in commandes) {
        if (commande.id == commandeId) {
          commande.status = nouveauStatus;
        }
      }
    });

    // Afficher un petit message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Statut changé en $nouveauStatus ✅"),
        backgroundColor:
        nouveauStatus == "livree" ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }



  Future<bool> createLivraison({
    required int commandeId,
    required String status,
    required String token,
  }) async {
    final url = Uri.parse("${AppConstants.serverUrl1}/delivery/livraison/create/");

    try {
      final response = await http.post(
        url,
        headers: {
          "Authorization": "Token $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "commande_id": commandeId,
          "statut": status,
        }),
      );

      if (response.statusCode == 201) {
        return true; // Succès
      } else {
        print("Erreur: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Exception: $e");
      return false;
    }
  }





  String capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {

    final token = loginBox.get("token", defaultValue: "");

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
      body: commandes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // On récupère la commande spécifique
            Builder(
            builder: (context) {

            final commande = commandes.firstWhere((c) => c.id == widget.commandeId,
            orElse: () => Commande(
            id: 0,
            code: '',
            status: '',
            statusDisplay: '',
            paymentMethod: '',
            paymentStatus: '',
            total_amount: 0.0,
            shippingAmount: 0.0,
            montantLivraison: 0.0,
            discountAmount: 0.0,
            totalAfterDiscount: 0.0,
            createdAt: '',
            updatedAt: '',
            etat: '',
            transactionApprouvee: false,
            boutique: 0,
            boutiqueNom: '',
            user: 0,
            coupon: 0,
            ddbankTransaction: 0,
            lieu_retrait: 0,
            lieu_retrait_nom: '',
            lieuRetraitAdresse: '',
            nom_destinataire: '',
            contact_livraison: '',
            archived: false,
            lignes: [],
            ),
            );
          return Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Date : ${commande.createdAt}",
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Moyen de paiement : Cash",
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    "Nom du client : ${commande.nom_destinataire} " ?? "Aida Diop",
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    "Contact de Livraison : ${commande.contact_livraison} " ?? "Aida Diop",
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    "Lieu de retrait : ${commande.lieu_retrait_nom}, ${commande.lieuRetraitAdresse} " ?? "Aida Diop",
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    "État de la commande : ${commande.status}",
                    style: TextStyle(
                      fontSize: 16,
                      color: commande.status == "livree"
                          ? Colors.green
                          : (commande.status == "canceled"
                          ? Colors.red
                          : Colors.orange),
                    ),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    "Total payé : ${commande.total_amount} F CFA",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(height: 25),



              // Container(
              //   margin: const EdgeInsets.all(2),
              //   child: ListTile(
              //     title: Text("Etat de livraison",
              //       style: TextStyle(
              //         fontWeight: FontWeight.bold,
              //         fontSize: 17,
              //         fontFamily: 'Segoe UI',
              //       ),
              //     ),
              //     // subtitle: Text("Montant: ${commande.totalAmount} | Statut: ${commande.status}"),
              //     trailing: Row(
              //       mainAxisSize: MainAxisSize.min,
              //       children: [
              //
              //
              //
              //         IconButton(
              //           icon: const Icon(Icons.check, color: Colors.green),
              //           // onPressed: () => changerStatus(commande.id as int, "livree"),
              //           onPressed: () => changerStatus(
              //             commande.id as int,
              //             "livree",
              //             token,
              //           ),
              //         ),
              //
              //
              //         IconButton(
              //           icon: const Icon(Icons.close, color: Colors.red),
              //           onPressed: () => changerStatus(
              //               commande.id as int,
              //               "canceled",
              //               token,
              //           ),
              //         ),
              //
              //
              //         //  apres endpoint set-status
              //
              //         // IconButton(
              //         //   icon: const Icon(Icons.check, color: Colors.green),
              //         //   onPressed: () => updateStatus(
              //         //     context: context,
              //         //     token: monToken, // stocké après connexion
              //         //     commandeId: commande.id as int,
              //         //     newStatus: "livree",
              //         //   ),
              //         // ),
              //         // IconButton(
              //         //   icon: const Icon(Icons.close, color: Colors.red),
              //         //   onPressed: () => updateStatus(
              //         //     context: context,
              //         //     token: monToken,
              //         //     commandeId: commande.id as int,
              //         //     newStatus: "canceled",
              //         //   ),
              //         // ),
              //
              //       ],
              //     ),
              //   ),
              // ),

                  //const Divider(height: 25),
                  const SizedBox(height: 18),

                  const Text(
                    "Produits commandés",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      fontFamily: 'Segoe UI',
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Affichage des produits de la commande
              commande.lignes!.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(8),
                itemCount: commande.lignes!.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.7, // ⬅️ réduit le ratio pour donner plus de hauteur
                ),
                itemBuilder: (context, index) {
                  final ligne = commande.lignes![index];

                  final produit = produits.firstWhere(
                        (p) => p.id == ligne.produit,
                    orElse: () => Produit(
                      id: 0,
                      name: capitalize(ligne.produitNom ?? "Produit inconnu"),
                      description: '',
                      price: "${ligne.prixUnitaire}",
                      prixActuel: " ",
                      stock: 0,
                      isActive: false,
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                      expirationDate: DateTime.now(),
                      imageUrl: '',
                      boutique: 0,
                      boutiqueNom: '',
                      categories: [],
                      categoriesDetail: [],
                    ),
                  );

                  // return ListeProduits.buildListeProduct(
                  //   image: produit.imageUrl,
                  //   name: produit.name,
                  //   description: produit.description,
                  //   price: produit.price,
                  //   quantite: ligne.quantite,
                  //   prixActuel: produit.prixActuel,
                  //   productId: produit.id,
                  //   onTap: () {
                  //     // Navigator.push(
                  //     //   context,
                  //     //   MaterialPageRoute(
                  //     //     builder: (context) => DetailProduit(productId: produit.id),
                  //     //   ),
                  //     // );
                  //   },
                  // );
                },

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