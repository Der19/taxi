// import 'package:dd_taxi/components/maps_error.dart';
// import 'package:dd_taxi/constants/app_colors.dart';
// import 'package:dd_taxi/pages/Home/Maps/cubit/map_cubit.dart';
// import 'package:dd_taxi/pages/Home/Maps/map_components/modal_bottom.dart';
// import 'package:dd_taxi/pages/Home/Maps/map_home.dart';
// import 'package:dd_taxi/pages/Home/Settings/settings.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/Pro/Home/Settings/settings.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/TaxiClient/GoogleMaps.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/TaxiClient/settings.dart';
import 'dart:convert';

import 'package:ddtransfer_test/Interfaces/Pages/Page11.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page12.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import '../../Constants/app_constants.dart';
import '../../Models/taxiClient/colis.dart';
import 'google_maps_controller.dart';

import '../Settings/settings.dart';
import 'GoogleMaps.dart';

class Page100 extends StatefulWidget {

  final Colis? course;

  const Page100({Key? key, this.course}) : super(key: key);

  @override
  State<Page100> createState() => _Page100State();
}

class _Page100State extends State<Page100> {

  bool isOnline = true;
  bool showNotification = true;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Colis> courses = [];

  Box? loginBox;
  Box? accountBox;


  Future<void> _fetchCourses() async {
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
        courses = data.map<Colis>((json) => Colis.fromJson(json)).toList();
      });
      print('courses apres fetch');
      print(courses.length);
    }
  } catch (e) {
    debugPrint("Erreur récupération courses: $e");
  }
 }

  Future<void> initHive() async {
    await Hive.initFlutter(); // si Hive n'est pas initialisé globalement
    loginBox = await Hive.openBox("login_data");
    accountBox = await Hive.openBox("account_data");
    await _fetchCourses();
    // await _fetchLivraisons();
    setState(() {}); // si nécessaire pour rafraîchir l'UI
  }

  void initState() {
    super.initState();
    // _fetchProduits();
    // _fetchCourses();
    initHive();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        key: _scaffoldKey,
        drawer: const Drawer(
          child: Settings(),
        ),
        body: Stack(
          children: [
            GoogleMaps(),
            if (showNotification)
              Positioned(
                bottom: 90, // hauteur au-dessus du bouton rond
                left: 16,
                right: 16,
                child: Dismissible(
                  key: const ValueKey('ride_notification'),
                  direction: DismissDirection.horizontal,
                  onDismissed: (_) {
                    setState(() {
                      showNotification = false;
                    });
                  },
                  child: _buildNotificationCard(context),
                ),
              ),

            Positioned(
              top: 90, // Adjust the top position according to your preference
              left: 10, // Adjust the left position according to your preference
              child: GestureDetector(
                onTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
                child: Container(
                  height: 50.0,
                  width: 50.0,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(
                      Radius.circular(100.0),
                    ),
                  ),
                  child: Icon(
                    Icons.menu,
                    color: Colors.blue,
                  ),
                ),
              ),
            ),


                        // Positioned(
            //   bottom: 0,
            //   left: 0,
            //   right: 0,
            //   child: Container(
            //     child: ShowModalFromTheBottom(),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }


  Widget _buildNotificationCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92), // 🔥 transparence
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Nom client
          Row(
            children: const [
              Text(
                'Itinéraire',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xff6d6868),
                  fontWeight: FontWeight.w300,
                ),
              ),
              Spacer(),
              Text(
                'Yoff -> Ouakam',
                // '${course.start} ',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xff6d6868),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          Divider(),

          // Prix
          Row(
            children: const [
              Text(
                'Valider',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xff6d6868),
                  fontWeight: FontWeight.w300,
                ),
              ),
              Spacer(),
              Text(
                '4500 FCFA',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xff6d6868),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          Divider(),

          const Text(
            'Trajet du client',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xff6d6868),
              fontWeight: FontWeight.w300,
            ),
          ),

          const SizedBox(height: 16),

          // Bouton Valider
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const Page12(),
                ),
              );
            },
            child: Container(
              width: 133,
              height: 31,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xffda0202), Color(0xff7b0505)],
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Center(
                child: Text(
                  'Valider',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

}
