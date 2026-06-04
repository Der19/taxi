import 'dart:convert';

import 'package:ddtransfer_test/Interfaces/Pages/Page100.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page12.dart';
import 'package:ddtransfer_test/Models/taxiClient/colis.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;

import '../../Constants/app_constants.dart';
import 'GoogleMaps.dart';
import 'Page11.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'Page30.dart'; // si tu utilises Google Maps

class Page10 extends StatefulWidget {

  int? coliId;
  Colis? coli;

  Page10({super.key, this.coli, this.coliId });

  @override
  State<Page10> createState() => Page10State();
}

class Page10State extends State<Page10> {

  bool isOnline = true;
  bool showNotification = true;

  List<Colis> colis= [];

  Box? loginBox;
  Box? accountBox;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void initState() {
    super.initState();
    initHive();
  }

  Future<void> initHive() async {
    await Hive.initFlutter(); // si Hive n'est pas initialisé globalement
    loginBox = await Hive.openBox("login_data");
    accountBox = await Hive.openBox("account_data");

    // Maintenant que Hive est prêt, on peut récupérer les courses

    final coli = colis.firstWhere(
            (p) => p.id == widget.coliId,
        orElse: () =>
            Colis(
              id: 0,
              client: 0,
              start: '',
              amount: 0,
            )
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xfffff7f7),
      body: SafeArea(
        child: Stack(
          children: [
            // ======= La map en fond =======
            // GoogleMap(
            //   initialCameraPosition: const CameraPosition(
            //     target: LatLng(14.6928, -17.4467), // Exemple coordonnées (Dakar)
            //     zoom: 12,
            //   ),
            //   myLocationEnabled: true,
            //   myLocationButtonEnabled: false,
            //   zoomControlsEnabled: false,
            // ),
            GoogleMaps(),

            // ======= Contenu de ton UI par-dessus =======

                const Spacer(),


              ],
            ),
        ),
          );
  }

}
