import 'dart:convert';
import 'package:ddtransfer_test/Interfaces/Pages/details_colis.dart';
import 'package:ddtransfer_test/Interfaces/Pages/details_colis1.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

import '../../../Constants/app_constants.dart';
import '../../../Models/taxiClient/colis.dart';
import '../../../Models/taxiClient/livraison.dart';

class ManageColis extends StatefulWidget {
  final Colis? colis;
  final Livraison? livraison;

  const ManageColis({super.key, this.colis, this.livraison});

  @override
  State<ManageColis> createState() => ManageColisState();
}

class ManageColisState extends State<ManageColis> {

  List<Colis> colis = [];
  bool isLoading = true;
  Box? loginBox;
  Box? accountBox;


  void initState() {
    super.initState();
    initHive();
  }

  Future<void> initHive() async {
    await Hive.initFlutter(); // si Hive n'est pas initialisé globalement
    loginBox = await Hive.openBox("login_data");
    accountBox = await Hive.openBox("account_data");

    // Maintenant que Hive est prêt, on peut récupérer les coliss
    await _fetchColis();

    // await _fetchLivraisons();

    setState(() {});
  }


  Future<void> _fetchColis() async {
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
          isLoading = false;
        });
        print('colis apres fetch');
        print(colis.length);

        // ⚡ Calculer la somme après que colis est rempli
        final total = calculerSommeMontants();
        debugPrint('Somme total des colis après fetch : $total');
      } else {
        setState(() { isLoading = false; });
      }
    } catch (e) {
      debugPrint("Erreur récupération colis: $e");
      setState(() { isLoading = false; });
    }
  }

  double calculerSommeMontants() {
    double total = 0;
    for (var coli in colis) {
      total += coli.amount;
    }
    debugPrint('    ####################    Somme total des colis  :   $total');
    return total;
  }


  @override
  Widget build(BuildContext context) {
    final total = calculerSommeMontants();

    final nombreCourses = colis.length;

    return Scaffold(

      backgroundColor: Color(0xfffef7ff),
      appBar: AppBar(
        title: const Text(
          "Historique des colis",
          style: TextStyle(
              fontFamily: 'Segoe UI',
              color: Colors.white
          ),
        ),
        backgroundColor: Colors.redAccent,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : colis.isEmpty
              ? const Center(child: Text("Aucun colis trouvé"))
              : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: colis.length,
        itemBuilder: (context, index) {
          final coli = colis[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailColis(coliId: coli.id),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(26),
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
                Container(
                width: 170, // largeur fixe
                // padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Coli ${coli.id}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          fontFamily: 'Segoe UI',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${coli.start}  ->  ${coli.end}   ",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        maxLines: 3,               // tu peux ajuster le nombre de lignes
                        overflow: TextOverflow.ellipsis, // affiche ... si trop long
                        softWrap: true,
                      ),
                    ],
                  ),
                  ),

                  // Montant total
                  Text(
                    "${coli.amount} F CFA",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                      fontSize: 15,
                      fontFamily: 'Segoe UI',
                    ),
                  ),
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
