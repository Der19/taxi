import 'Page3.dart';
import 'Page5.dart';
import 'package:flutter/material.dart';

class Page4 extends StatefulWidget {
  const Page4({super.key});

  @override
  State<Page4> createState() => Page4State();
}

class Page4State extends State<Page4> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffffffff),
      body: SafeArea(
        child: Column(
          children: [
            // Logo/Image en haut
            Container(
              margin: const EdgeInsets.only(top: 60.0, bottom: 60.0),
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

            // Champ code PIN
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 10.0),
              child: Container(
                width: double.infinity,
                height: 58.0,
                decoration: BoxDecoration(
                  color: const Color(0xffffffff),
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
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '* * * *',
                      style: TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 25,
                        color: Color(0xff6d6868),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Option WhatsApp
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 20.0),
              child: Container(
                width: double.infinity,
                height: 58.0,
                decoration: BoxDecoration(
                  // color: const Color(0x996d6868),
                  color: Colors.grey[400],

                  borderRadius: BorderRadius.circular(19.0),
                  border: Border.all(width: 1.0, color: const Color(0x99707070)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x45000000),
                      offset: Offset(0, 3),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'Renvoyer par Watsapp 30s',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 17,
                      color: Color(0xff6d6868),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

            // Option standard
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 10.0),
              child: Container(
                width: double.infinity,
                height: 58.0,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(19.0),
                  border: Border.all(width: 1.0, color: const Color(0x99707070)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x45000000),
                      offset: Offset(0, 3),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'Renvoyer 30s',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 17,
                      color: Color(0xff6d6868),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

            // Espace avant le bouton
            Expanded(child: Container()),

            // Bouton Valider
            Container(
              margin: const EdgeInsets.only(bottom: 40.0, left: 40.0, right: 40.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Page5(),
                    ),
                  );
                },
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
            ),
          ],
        ),
      ),
    );
  }
}