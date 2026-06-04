import 'Page4.dart';
import 'package:flutter/material.dart';
// import './Page4.dart';

class Page_3 extends StatefulWidget {
  const Page_3({super.key});

  @override
  State<Page_3> createState() => Page_3State();
}

class Page_3State extends State<Page_3> {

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
                    image: AssetImage(''), // Ajoutez votre image ici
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

            // Champ Sénégal
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40.0),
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Sénégal',
                      style: TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 25,
                        color: const Color(0xff6d6868),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Espace entre les champs
            const SizedBox(height: 30.0),

            // Champ téléphone
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40.0),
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '+221 77 750 55 02',
                      style: TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 25,
                        color: const Color(0xff6d6868),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Espace avant le bouton
            Expanded(child: Container()),

            // Bouton Valider
            Container(
              margin: const EdgeInsets.only(bottom: 95.0, left: 40.0, right: 40.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Page4(),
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