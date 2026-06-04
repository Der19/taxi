import 'Page6.dart';
import 'package:flutter/material.dart';


class Page5 extends StatefulWidget {
  const Page5({super.key});

  @override
  State<Page5> createState() => Page5State();
}

class Page5State extends State<Page5> {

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
              margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 30.0),
              child: const Text(
                'Est ce que vous avez une voiture\nou un moto ?',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 25,
                  color: Color(0xff6d6868),
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // Row avec deux options
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Option 1
                  Container(
                    width: 155.0,
                    height: 64.0,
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
                  ),

                  // Option 2
                  Container(
                    width: 155.0,
                    height: 64.0,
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
                      builder: (context) => const Page6(),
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