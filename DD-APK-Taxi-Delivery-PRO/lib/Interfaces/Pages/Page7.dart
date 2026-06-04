import 'package:ddtransfer_test/Interfaces/Pages/login_page.dart';
import 'package:ddtransfer_test/Interfaces/Pages/register_page.dart';

import 'infos_vehicule.dart';
import 'package:flutter/material.dart';

class Page7 extends StatefulWidget {
  const Page7({super.key});

  @override
  State<Page7> createState() => Page7State();
}

class Page7State extends State<Page7> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffffffff),
      body: SafeArea(
        child: Column(
          children: [
            // Logo/Image en haut
            Container(
              margin: const EdgeInsets.only(top: 60.0, bottom: 40.0),
              child: Container(
                width: 193.0,
                height: 193.0,
                decoration: BoxDecoration(
                  image: const DecorationImage(
                    image: AssetImage(''),
                    fit: BoxFit.fill,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x8f000000),
                      offset: Offset(0, 3),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),

            // Texte question
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: const Text(
                'Est ce que vous possédez une moto\nou une moto à louer ?',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 22,
                  color: Color(0xff6d6868),
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // Options sélection
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 19.0, vertical: 20.0),
              child: Container(
                width: double.infinity,
                height: 46.0,
                decoration: BoxDecoration(
                  color: const Color(0xffffffff),
                  borderRadius: BorderRadius.circular(28.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x7a000000),
                      offset: Offset(0, 3),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Fond sélectionné (à droite)
                    Container(
                      margin: const EdgeInsets.only(right: 20.0), // 181 - 67 (décalage)
                      width: 161.0,
                      height: 46.0,
                      decoration: BoxDecoration(
                        color: const Color(0x5e6d6868),
                        borderRadius: BorderRadius.circular(28.0),
                      ),
                    ),

                    // Options
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Option "Ta moto"
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.only(left: 35.0),
                            child: const Text(
                              'Ta moto',
                              style: TextStyle(
                                fontFamily: 'Segoe UI',
                                fontSize: 20,
                                color: Color(0xff6d6868),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                        // Option "Moto Louer"
                        Container(
                          padding: const EdgeInsets.only(right: 37.0),
                          child: const Text(
                            'Moto Louer',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 20,
                              color: Color(0xff6d6868),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Espace avant le bouton
            Expanded(child: Container()),

            // Bouton Valider
            Container(
              margin: const EdgeInsets.only(bottom: 25.0, left: 40.0, right: 40.0),
              child: Container(
                width: double.infinity,
                height: 58.0,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment(0.0, -1.0),
                    end: Alignment(0.0, 1.0),
                    colors: [Color(0xffda0202), Color(0xff7b0505)],
                    stops: [0.0, 1.0],
                  ),
                  borderRadius: BorderRadius.circular(19.0),
                  border: Border.all(width: 1.0, color: const Color(0xff707070)),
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
                      fontSize: 29,
                      color: Color(0xffffffff),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}