import 'package:ddtransfer_test/Interfaces/Pages/GoogleMaps.dart';

import 'Page12.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // si tu utilises Google Maps


class Page11 extends StatefulWidget {
  const Page11({super.key});

  @override
  State<Page11> createState() => Page11State();
}

class Page11State extends State<Page11> {

  bool isOnline = true;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,

      backgroundColor: const Color(0xfffff7f7),
      body: SafeArea(

        child: Stack(
          children: [
            // ======= La map en fond =======
            GoogleMaps(),

            // ======= Contenu de ton UI par-dessus =======

            Column(
            children: [
              // Header
              Container(
                margin: const EdgeInsets.only(top: 20.0, left: 14.0),
                child: Row(
                  children: [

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

                    // Cercle vert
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
                    Container(
                      margin: const EdgeInsets.only(right: 22.0),
                      child: Icon(Icons.menu, size: 24.0, color: const Color(0xff6d6868)),
                    ),
                  ],
                ),
              ),

              // Carte ou image de fond
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(''),
                      fit: BoxFit.cover,
                    ),
                  ),
                  margin: const EdgeInsets.all(0),
                ),
              ),

              // Bouton d'action en bas
              Container(
                margin: const EdgeInsets.only(bottom: 16.0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Page12(),
                      ),
                    );
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Cercle blanc extérieur
                      Container(
                        width: 53.0,
                        height: 53.0,
                        decoration: BoxDecoration(
                          color: const Color(0xffffffff),
                          borderRadius: BorderRadius.circular(26.5),
                          border: Border.all(width: 1.0, color: const Color(0xff707070)),
                        ),
                      ),

                      // Cercle rouge moyen
                      Container(
                        width: 41.0,
                        height: 41.0,
                        decoration: BoxDecoration(
                          color: const Color(0x7dff0000),
                          borderRadius: BorderRadius.circular(20.5),
                        ),
                      ),

                      // Cercle rouge foncé intérieur
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Page12(),
                        ),
                      );
                    },
                    child:
                    Container(
                        width: 27.0,
                        height: 27.0,
                        decoration: BoxDecoration(
                          color: const Color(0xdeff0000),
                          borderRadius: BorderRadius.circular(13.5),
                        ),
                      ),
                  ),
                    ],
                  ),
                ),
              ),
            ],
           ),
          ],
      ),
      ),
    );
  }
}