import 'Page30.dart';
import 'package:flutter/material.dart';

class Page19 extends StatefulWidget {
  const Page19({super.key});

  @override
  State<Page19> createState() => Page19State();
}

class Page19State extends State<Page19> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffff7f7),
      body: SafeArea(
        child: Column(
          children: [
            // Header avec retour
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Page30(),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(top: 20.0, left: 14.0),
                child: Row(
                  children: [
                    // Cercle vert
                    Container(
                      width: 21.0,
                      height: 21.0,
                      margin: const EdgeInsets.only(left: 37.0),
                      decoration: BoxDecoration(
                        color: const Color(0xff00ff29),
                        borderRadius: BorderRadius.circular(10.5),
                      ),
                    ),
                    const SizedBox(width: 10.0),

                    // Status en ligne
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                      decoration: BoxDecoration(
                        color: const Color(0xff040404),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: const Text(
                        'En ligne',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 15,
                          color: Color(0xff6d6868),
                          fontWeight: FontWeight.w700,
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

                    // Icon notification
                    Container(
                      margin: const EdgeInsets.only(right: 17.0),
                      child: Icon(Icons.notifications, size: 25.0, color: const Color(0xff6d6868)),
                    ),
                  ],
                ),
              ),
            ),

            // Carte commande
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 11.0, vertical: 20.0),
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13.0),
              ),
              child: Column(
                children: [
                  // Nom client
                  Row(
                    children: [
                      const Text(
                        'Nom',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 14,
                          color: Color(0xff6d6868),
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      Expanded(child: Container()),
                      const Text(
                        'Amadou Gueye',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 18,
                          color: Color(0xff6d6868),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  // Séparateur
                  Container(
                    height: 1.0,
                    color: const Color(0xff707070).withOpacity(0.3),
                    margin: const EdgeInsets.symmetric(vertical: 10.0),
                  ),

                  // Prix
                  Row(
                    children: [
                      const Text(
                        'Valider',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 14,
                          color: Color(0xff6d6868),
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      Expanded(child: Container()),
                      const Text(
                        '4500 FCFA',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 18,
                          color: Color(0xff6d6868),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  // Séparateur
                  Container(
                    height: 1.0,
                    color: const Color(0xff707070).withOpacity(0.3),
                    margin: const EdgeInsets.symmetric(vertical: 10.0),
                  ),

                  // Trajet
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Trajet du client',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 14,
                          color: Color(0xff6d6868),
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ],
                  ),

                  // Bouton Valider
                  Container(
                    margin: const EdgeInsets.only(top: 20.0),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Page30(),
                          ),
                        );
                      },
                      child: Container(
                        width: 133.0,
                        height: 31.0,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment(0.0, -1.0),
                            end: Alignment(0.0, 1.0),
                            colors: [Color(0xffda0202), Color(0xff7b0505)],
                            stops: [0.0, 1.0],
                          ),
                          borderRadius: BorderRadius.circular(4.0),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x73000000),
                              offset: Offset(0, 3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'Valider',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 15,
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Espace
            Expanded(child: Container()),

            // Navigation bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 52.0, vertical: 18.0),
              height: 63.0,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment(0.0, -0.506),
                  end: Alignment(0.0, 1.458),
                  colors: [Color(0xffeb0000), Color(0xff570505)],
                  stops: [0.0, 1.0],
                ),
                borderRadius: BorderRadius.circular(19.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Icon(Icons.receipt, size: 26.5, color: Colors.white),
                  Icon(Icons.money, size: 27.8, color: Colors.white),
                  Icon(Icons.chat, size: 34.6, color: Colors.white),
                  Icon(Icons.person, size: 32.2, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}