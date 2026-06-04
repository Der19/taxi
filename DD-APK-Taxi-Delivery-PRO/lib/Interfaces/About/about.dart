import 'dart:convert';
import 'package:ddtransfer_test/Models/commande.dart';
import 'package:ddtransfer_test/Models/produit.dart';
import 'package:ddtransfer_test/Models/reduction.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../../Shared_Configs/shared_config.dart';

class AboutPage extends StatefulWidget {

  final Reduction? reduction;
  final Commande? commande;


  const AboutPage({super.key, this.reduction, this.commande});

  @override
  State<AboutPage> createState() => AboutPageState();
}

class AboutPageState extends State<AboutPage> with TickerProviderStateMixin  {

  List<Reduction> reductions = [];

  List<Commande> commandes = [];


  // Lien vers ton site ou politique de confidentialité
  final String privacyPolicyUrl = "https://docs.google.com/document/d/1o26eq4Z2xAj-Gek3KShChplfggqA6YJ7Bzb-a1vNC20/view?usp=sharing";


  void _launchURL(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible d’ouvrir le lien')),
      );
    }
  }


  Future<void> _fetchReductions() async {
    final box = Hive.box("account_data");
    final token = box.get("token");

    if (token == null) {
      print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
      return;
    }

    print('🔑 token trouvé : $token');

    final url = Uri.parse("${SharedConfig.BASE_URL}ddecommerce/reductions/");
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Token $token',
        'Content-Type': 'application/json',
      },
    );

    print("📡 Statut code : ${response.statusCode}");
    print("🧾 Réponse brute : ${response.body}");

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      // Cas 1 : c’est une liste directe
      List<dynamic> data = [];
      if (decoded is List) {
        data = decoded;
      }
      // Cas 2 : c’est un objet avec une clé 'results'
      else if (decoded is Map && decoded.containsKey('results')) {
        data = decoded['results'];
      }

      setState(() {
        reductions = data.map((c) => Reduction.fromJson(c)).toList();
      });

      print('✅ ${reductions.length} réductions chargées :');
      for (var r in reductions) {
        print('➡️ ${r.produitNom} (${r.pourcentage}%)');
      }
    } else {
      print('❌ Erreur lors du chargement des réductions : ${response.statusCode}');
      print('🧾 Corps : ${response.body}');
    }
  }




  // Future<void> _fetchCommandes() async {
  //   final box = Hive.box("account_data");
  //   final token = box.get("token");
  //
  //   if (token == null) {
  //     print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
  //     return;
  //   }
  //
  //   print('🔑 token trouvé : $token');
  //
  //   final url = Uri.parse("${SharedConfig.BASE_URL}ddecommerce/commandes/");
  //   final response = await http.get(
  //     url,
  //     headers: {
  //       'Authorization': 'Token $token',
  //       'Content-Type': 'application/json',
  //     },
  //   );
  //
  //   print("📡 Statut code : ${response.statusCode}");
  //   print("🧾 Réponse brute : ${response.body}");
  //
  //   if (response.statusCode == 200) {
  //     final decoded = jsonDecode(response.body);
  //
  //     // Cas 1 : c’est une liste directe
  //     List<dynamic> data = [];
  //     if (decoded is List) {
  //       data = decoded;
  //     }
  //     // Cas 2 : c’est un objet avec une clé 'results'
  //     else if (decoded is Map && decoded.containsKey('results')) {
  //       data = decoded['results'];
  //     }
  //
  //     setState(() {
  //       commandes = data.map((c) => Commande.fromJson(c)).toList();
  //     });
  //
  //     print('✅ ${commandes.length} réductions chargées :');
  //     for (var c in commandes) {
  //       print('➡️   ${c.id}   :    ${c.lignes} ');
  //     }
  //   } else {
  //     print('❌ Erreur lors du chargement des réductions : ${response.statusCode}');
  //     print('🧾 Corps : ${response.body}');
  //   }
  // }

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
    _init();
  }

  Future<void> _init() async {
    print('  ####    _init   ###   : $reductions');

    await _fetchReductions();
    print('✅ Reductions chargées : $reductions');

    print('####################################');

    await _fetchCommandes();
    print('✅ Commandes chargées : $commandes');

  }

  @override
  Widget build(BuildContext context) {

    print('    page   about.dart   ');
    print('        reductions     :    $reductions ');


    return Scaffold(
      backgroundColor: Color(0xfffef7ff),
      appBar: AppBar(
                title: Text(
            "À propos",
          style: TextStyle(
              color: Colors.black,
              fontFamily: 'Segoe UI',
          ),
        ),
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),

        child: ListView(
          children: [
            // Logo ou icône de l’application
            Center(
              child: Icon(Icons.info_outline, size: 80, color: Colors.blueAccent),
            ),
            SizedBox(height: 20),

            // Nom de l’application
            Center(
              child: Text(
                "DiingDong",
                style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold,
                    fontFamily: 'Segoe UI',
                ),
              ),
            ),
            SizedBox(height: 10),

            // Version de l’application
            Center(
              child: Text(
                "Version 1.0.0",
                style: TextStyle(color: Colors.grey),
              ),
            ),
            SizedBox(height: 30),

            Text(
              "À propos de l'application",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Segoe UI',
              ),
            ),
            SizedBox(height: 10),
            Text(
              " Notre application est conçue pour faciliter vos transactions, vos paiements, et la gestion de vos services en toute sécurité. Nous nous engageons à offrir une expérience fluide, rapide et sécurisée.",
              style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Segoe UI',
              ),
            ),
            SizedBox(height: 25),

            // Text(
            //   "Développeur",
            //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            // ),
            // SizedBox(height: 10),
            // Text(
            //   "Aida Magou Diop\nÉtudiante en Master Génie Logiciel & Développeuse Full Stack",
            //   style: TextStyle(fontSize: 16),
            // ),
            // SizedBox(height: 25),

            Text(
              "Liens utiles",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Segoe UI',
              ),
            ),
            ListTile(
              leading: Icon(Icons.privacy_tip),
              title: Text("Politique de confidentialité",
                style: TextStyle(
                  color: Colors.red,
                  //           fontWeight: FontWeight.bold,
                  fontWeight: FontWeight.bold ,
                  fontFamily: 'Segoe UI',
                ),
              ),
              trailing: Icon(Icons.open_in_new),
              onTap: () => _launchURL(context, privacyPolicyUrl),
            ),
            ListTile(
              leading: Icon(Icons.web),
              title: Text("Visiter notre site",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Segoe UI',
                ),
              ),
              trailing: Icon(Icons.open_in_new),
              onTap: () => _launchURL(context, "https://www.rezilux.com/"),
            ),
          ],
        ),
      ),
    );
  }
}


