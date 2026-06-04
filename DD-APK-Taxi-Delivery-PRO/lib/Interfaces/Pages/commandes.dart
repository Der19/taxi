
import 'dart:convert';
import 'package:ddtransfer_test/Constants/app_constants.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/Details/detail_commande.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/TaxiClient/HomeMap.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/navigation_conf.dart';
import 'package:ddtransfer_test/Models/commande.dart';
import 'package:ddtransfer_test/Models/taxiClient/colis.dart';
import 'package:ddtransfer_test/Models/taxiClient/livraison.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;

import 'details_colis.dart';

// import '../../Shared_Configs/shared_config.dart';


class Courses extends StatefulWidget {

  int? courseId;

  Courses({super.key, this.courseId});


  @override
  _CoursesState createState() => _CoursesState();
}

class _CoursesState extends State<Courses> {

  List<Colis> courses = [];
  List<Commande> commandes = [];

  List<Livraison> livraisons = [];

  Box? loginBox;
  Box? accountBox;


  @override
  // Widget build(BuildContext context) {
  //   final Box boxAccount = Hive.box("account_data");
  //   return Scaffold(
  //       // backgroundColor: const Color(0xffed3b49),
  //       extendBodyBehindAppBar: true,
  //   );
  // }


  Future<void> _fetchCommandes1() async {
    try {
      // final box = Hive.box("account_data");
      // final token = box.get("token");

      final box = Hive.box("account_data");
      // final token = box.get("token");
      final token = loginBox?.get("token", defaultValue: "");

      if (token == null) {
        print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
        return;
      }
      // print('token   $token');

      final response = await http.get(
        Uri.parse("${AppConstants.deliveryUrl}/colis/mes-colis/"),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          courses = data.map<Colis>((json) => Colis.fromJson(json)).toList();
        });
        print('courses apres fetch');
        print(courses.length);
      }
    } catch (e) {
      debugPrint("Erreur récupération courses: $e");
    }
  }

  Future<void> _fetchCommandes() async {
    try {
      // final box = Hive.box("account_data");
      // final token = box.get("token");

      final box = Hive.box("account_data");
      // final token = box.get("token");
      final token = loginBox?.get("token", defaultValue: "");

      if (token == null) {
        print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
        return;
      }
      // print('token   $token');

      final response = await http.get(
        Uri.parse("${AppConstants.serverUrl2}/ddecommerce/commandes"),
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
    // _fetchCommandes();
    initHive();
    // _loadQuartiers();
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
      // print('token   $token');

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
        print(livraisons);

      }
      else {
        debugPrint(' livraisons non recuperees');
      }
    } catch (e) {
      debugPrint("Erreur récupération livraisons: $e");
    }
  }


  Future<void> initHive() async {
    await Hive.initFlutter(); // si Hive n'est pas initialisé globalement
    loginBox = await Hive.openBox("login_data");
    accountBox = await Hive.openBox("account_data");

    // Maintenant que Hive est prêt, on peut récupérer les courses
    await _fetchCommandes();

    await _fetchLivraisons();

    setState(() {}); // si nécessaire pour rafraîchir l'UI
  }



  Widget build(BuildContext context) {

    final token = loginBox?.get("token", defaultValue: "");

    return Scaffold(

      backgroundColor: Color(0xfffef7ff),
      appBar: AppBar(
        title: const Text(
          "Historique des commandes",
          style: TextStyle(
              fontFamily: 'Segoe UI',
              color: Colors.white
          ),
        ),
        backgroundColor: Colors.redAccent,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: courses.isEmpty
          ? const
      Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: courses.length,
        itemBuilder: (context, index) {
          // final course = courses[index];
          final course = courses.reversed.toList()[index];

          final livraison = livraisons.firstWhere((l) => l.commandeId == course.id,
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

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailColis(coliId: course.id),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Infos de gauche
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Colis ${course.id}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Segoe UI',
                        ),
                      ),
                      const SizedBox(height: 4),

                      Container(
                        width: 160, // largeur fixe
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          "${course.start} -> ${course.end}",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                          maxLines: 2,               // tu peux ajuster le nombre de lignes
                          overflow: TextOverflow.ellipsis, // affiche ... si trop long
                          softWrap: true,
                        ),
                      ),


                    ],
                  ),

                  // Montant total
                  // if(course.state == 'canceled'){
                  // child: Text(
                  //   "${course.amount} F CFA",
                  //   style: const TextStyle(
                  //     fontWeight: FontWeight.bold,
                  //     color: Colors.redAccent,
                  //     fontSize: 16,
                  //     fontFamily: 'Segoe UI',
                  //   ),
                  // ),
                  // }
                  Text(
                    "${course.amount} FCFA",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      // color: Colors.redAccent,
                      color: livraison.statut == "livree"
                        ? Colors.green[600]
                        : livraison.statut == "canceled"
                        ? Colors.red
                        : Colors.blue[800], // pour "en_attente" ou autre
                      fontSize: 16,
                      fontFamily: 'Segoe UI',

                    ),
                  ),

                  //
                  // ElevatedButton(
                  //   // onPressed: isLoading ? null : _validerCommande,
                  //   onPressed: () {
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(builder: (context) => HomeMap()),
                  //     );
                  //   },
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: const Color(0xffed3b49),
                  //     foregroundColor: Colors.white,
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(10),
                  //     ),
                  //     padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  //   ),
                  //   child:
                  //   // isLoading
                  //   //     ? const CircularProgressIndicator(color: Colors.white)
                  //   //     : const
                  //   Text(
                  //     'Ajouter un lieu de retrait',
                  //     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  //   ),
                  // ),

                ],

              ),

            ),
          );
        },
      ),
      // bottomNavigationBar: NavigationConf.buildBottomBar(context),
    );
  }

}




