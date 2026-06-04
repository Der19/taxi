import 'Page37.dart';
import 'package:flutter/material.dart';

class Page31 extends StatefulWidget {
  const Page31({super.key});

  @override
  State<Page31> createState() => Page31State();
}

class Page31State extends State<Page31> {


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffff7f7),
      body: SafeArea(
        child: Column(
          children: [
            // Image de fond
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(''),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // Section infos en bas
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 50.0),
              child: Column(
                children: [
                  // Arrivée à destination
                  Container(
                    margin: const EdgeInsets.only(bottom: 10.0),
                    child: const Text(
                      'Arrivé à destination',
                      style: TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 25,
                        color: Color(0xffe7aa09),
                      ),
                    ),
                  ),

                  // Infos distance et heure
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 96.0,
                            height: 34.0,
                            color: const Color(0xffffffff),
                          ),
                          const SizedBox(height: 5.0),
                          const Text(
                            '0 m',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 21,
                              color: Color(0xff6d6868),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            width: 103.0,
                            height: 34.0,
                            color: const Color(0xffffffff),
                          ),
                          const SizedBox(height: 5.0),
                          const Text(
                            '13 : 03',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 21,
                              color: Color(0xff6d6868),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            width: 96.0,
                            height: 34.0,
                            color: const Color(0xffffffff),
                          ),
                          const SizedBox(height: 5.0),
                          Icon(Icons.navigation, size: 35.0, color: const Color(0xff0262f1)),
                        ],
                      ),
                    ],
                  ),

                  // Zone de saisie
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 30.0),
                    height: 41.0,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18.0),
                      border: Border.all(width: 1.0, color: const Color(0xff707070)),
                    ),
                  ),
                ],
              ),
            ),


            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Page37(),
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
          ],
        ),
      ),
    );
  }
}