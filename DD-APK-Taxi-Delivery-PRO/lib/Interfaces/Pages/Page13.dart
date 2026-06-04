import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

import '../../Constants/app_constants.dart';
import '../../Models/taxiClient/colis.dart';
import '../../Models/taxiClient/livraison.dart';
import 'Navigation.dart';
import 'Page19.dart';
import 'package:flutter/material.dart';

import 'details_colis.dart';

class Page13 extends StatefulWidget {
  final Colis? course;
  final Livraison? livraison;

  const Page13({super.key, this.livraison, this.course});

  @override
  State<Page13> createState() => Page13State();
}

class Page13State extends State<Page13> {

  bool isOnline = true;
  double totalJour = 0.0;
  bool isLoading = true;

  List<Colis> courses = [];
  List<Colis> colis = [];
  List<Colis> todayColis = [];
  List<Colis> coursesByDate = [];
  List<Livraison> livraisons = [];

  Box? loginBox;
  Box? accountBox;


  Future<void> _fetchLivraisons() async {
    try {
      final box = Hive.box("account_data");
      // final token = box.get("token");
      loginBox = await Hive.openBox("login_data");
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


  bool isToday(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }


  Future<void> _fetchColis() async {
    try {
      loginBox = await Hive.openBox("login_data");
      final token = loginBox?.get("token", defaultValue: "");
      if (token == null) return;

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
          todayColis = data.map<Colis>((json) => Colis.fromJson(json)).toList();
          todayColis = todayColis.where((c) => isToday(c.created)).toList();
          isLoading = false;
        });

        // ⚡ Filtrer uniquement les colis d'aujourd'hui
        debugPrint("📦 Colis user aujourd’hui: ${todayColis.length}");
        debugPrint("${todayColis.toString()}");
      }else {
        setState(() {
          isLoading = false; // ⚡ pour stopper le loader si erreur
        });
      }
    } catch (e) {
      debugPrint("Erreur récupération colis: $e");
    }
  }

  //
  // Future<void> fetchCoursesByDate(DateTime date) async {
  //   final formattedDate =
  //       "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  //
  //   final response = await http.get(
  //     Uri.parse('${AppConstants.serverUrl1}/course/by-date/?date=$formattedDate'),
  //   );
  //
  //   if (response.statusCode == 200) {
  //     final List data = jsonDecode(response.body);
  //
  //     setState(() {
  //       coursesByDate = data.map((e) => Colis.fromJson(e)).toList();
  //     });
  //
  //     debugPrint("📅 Courses aujourd'hui: ${coursesByDate.length}");
  //   } else {
  //     throw Exception('Erreur chargement courses');
  //   }
  // }

  //
  // Future<void> chargerTotalDuJour() async {
  //   setState(() {
  //     isLoading = true;
  //   });
  //
  //   // date fixe demandée
  //   final date = DateTime.now();
  //   // (2025, 11, 20)
  //
  //   await fetchCoursesByDate(date); // 👈 attendre les courses
  //
  //   setState(() {
  //     totalJour = calculerTotal(courses); // 👈 calcul APRES fetch
  //     isLoading = false;
  //   });
  // }


  double calculerTotal(List<Colis> courses) {
    return courses.fold(
      0.0,
          (sum, course) => sum + course.amount,
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchLivraisons();
      // chargerTotalDuJour();
    _fetchColis();

    // ⚡ important : attendre que fetchCoursesByDate et _fetchColis soient terminés
    // Future.wait([
    //   chargerTotalDuJour(),
    //   _fetchColis(),
    // ]).then((_) {
    //   setState(() {
    //     isLoading = false;
    //   });
    // });
  }


  // double calculerSommeMontants() {
  //   double total = 0;
  //   for (var coli in colis) {
  //     total += coli.amount;
  //   }
  //   debugPrint('    ####################    Somme total des colis  :   $total');
  //   return total;
  // }

  @override
  Widget build(BuildContext context) {

    // final total = calculerSommeMontants();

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
                    onTap: () {
                      setState(() {
                        isOnline = !isOnline;
                      });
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

                  // Icon menu
                  Navigation.buildMenu(context),

                ],
              ),
            ),

            // Titre Argent
            Container(
              margin: const EdgeInsets.only(top: 20.0),
              child: const Text(
                'Argent',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 27,
                  color: Color(0xff6d6868),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            // Section du jour
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 37.0, vertical: 20.0),
              padding: const EdgeInsets.all(15.0),
              decoration: BoxDecoration(
                color: const Color(0xffececec),
                borderRadius: BorderRadius.circular(14.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 28.0, color: const Color(0xff6d6868)),
                      const SizedBox(width: 15.0),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Aujourd\'hui',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 17,
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 5.0),
                          Text(
                            'Tout semble être en ordre',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 11,
                              color: Color(0x99000000),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    '${totalJour.toStringAsFixed(0)} FCFA',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Section limite de solde
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 47.0, vertical: 10.0),
              padding: const EdgeInsets.all(15.0),
              decoration: BoxDecoration(
                color: const Color(0xffececec),
                borderRadius: BorderRadius.circular(14.0),
              ),
              child: Row(
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Limite du solde',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 17,
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 5.0),
                      Text(
                        'Tout semble être en ordre',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 11,
                          color: Color(0x99000000),
                        ),
                      ),
                    ],
                  ),
                  Expanded(child: Container()),
                  Icon(Icons.arrow_forward_ios, size: 17.0, color: const Color(0xff6d6868)),
                ],
              ),
            ),

            // Autres sections (vides pour l'exemple)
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

            // Navigation bar (simplifiée)
            Navigation.buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  Widget bodyContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    // ⚡ tous les colis du user d'aujourd'hui
    // List<Colis> userTodayCourses = colis.where((c) => isToday(c.created)).toList();

    if (todayColis.isEmpty) {
      return const Center(
        child: Text(
          'Aucune course pour cette date',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    final reversedCourses = todayColis.reversed.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reversedCourses.length,
      itemBuilder: (context, index) {
        final course = reversedCourses[index];
        final livraison = livraisons.firstWhere(
              (l) => l.commandeId == course.id,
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

        return courseItem(course, livraison);
      },
    );
  }


  Widget courseItem(Colis course, Livraison livraison) {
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
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Infos gauche
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Colis ${course.id}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),

                SizedBox(
                  width: 160,
                  child: Text(
                    "${course.start} → ${course.end}",
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            // Statut (optionnel)
            Text(
              "${livraison.statut ?? "En cours"}",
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
          ],
        ),
      ),
    );
  }


}