import 'Page31.dart';
import 'package:flutter/material.dart';

class Page30 extends StatefulWidget {
  const Page30({super.key});

  @override
  State<Page30> createState() => Page30State();
}

class Page30State extends State<Page30> {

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

                  // Bouton action
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 85.0, vertical: 20.0),
                    padding: const EdgeInsets.all(15.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(19.0),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x29000000),
                          offset: Offset(0, 3),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Column(
                      children: [
                        Text(
                          'APPUYER',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 35,
                            color: Color(0xff6d6868),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 5.0),
                        Text(
                          'Pour le nouveau destination',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 17,
                            // color: Color(0x336d6868),
                            color: Colors.black,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),



            Container(
            margin: const EdgeInsets.only(bottom: 40.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Page31(),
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
    );
  }
}