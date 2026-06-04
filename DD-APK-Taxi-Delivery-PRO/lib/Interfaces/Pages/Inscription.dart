import 'Page10.dart';
import 'package:flutter/material.dart';

class Inscription extends StatefulWidget {
  const Inscription({super.key});

  @override
  State<Inscription> createState() => InscriptionState();
}

class InscriptionState extends State<Inscription> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffffffff),
      body: SafeArea(
        child: Column(
          children: [
            // Logo/Image en haut
            Container(
              margin: const EdgeInsets.only(top: 40.0, bottom: 20.0),
              child: Container(
                width: 121.0,
                height: 121.0,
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

            // Titre S'inscrire
            Container(
              margin: const EdgeInsets.only(bottom: 20.0),
              child: const Text(
                'S\'inscrire     toi !',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 22,
                  color: Color(0xff6d6868),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            // Formulaire inscription
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: const Color(0xfff8f8f8),
                borderRadius: BorderRadius.circular(30.0),
              ),
              child: Column(
                children: [

                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Nom',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 18,
                            color: Color(0xff6d6868),
                          ),
                        ),
                        Icon(Icons.arrow_drop_down, size: 24, color: const Color(0xff6d6868)),
                      ],
                    ),
                  ),
                  Container(
                    height: 1.0,
                    color: const Color(0xff707070).withOpacity(0.5),
                    margin: const EdgeInsets.symmetric(vertical: 5.0),
                  ),


                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Prenom',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 18,
                            color: Color(0xff6d6868),
                          ),
                        ),
                        Icon(Icons.arrow_drop_down, size: 24, color: const Color(0xff6d6868)),
                      ],
                    ),
                  ),
                  Container(
                    height: 1.0,
                    color: const Color(0xff707070).withOpacity(0.5),
                    margin: const EdgeInsets.symmetric(vertical: 5.0),
                  ),


                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'N° de permis',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 18,
                            color: Color(0xff6d6868),
                          ),
                        ),
                        Icon(Icons.arrow_drop_down, size: 24, color: const Color(0xff6d6868)),
                      ],
                    ),
                  ),
                  Container(
                    height: 1.0,
                    color: const Color(0xff707070).withOpacity(0.5),
                    margin: const EdgeInsets.symmetric(vertical: 5.0),
                  ),

                  //
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Date d\'émission',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 18,
                            color: Color(0xff6d6868),
                          ),
                        ),
                        Icon(Icons.arrow_drop_down, size: 24, color: const Color(0xff6d6868)),
                      ],
                    ),
                  ),
                  Container(
                    height: 1.0,
                    color: const Color(0xff707070).withOpacity(0.5),
                    margin: const EdgeInsets.symmetric(vertical: 5.0),
                  ),


                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Assurance',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 18,
                            color: Color(0xff6d6868),
                          ),
                        ),
                        Icon(Icons.arrow_drop_down, size: 24, color: const Color(0xff6d6868)),
                      ],
                    ),
                  ),
                ],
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
                      builder: (context) => Page10(),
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