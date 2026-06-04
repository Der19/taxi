import 'package:ddtransfer_test/Interfaces/popups.dart';
import 'package:ddtransfer_test/Services/Popups/popups.dart';
import 'package:flutter/material.dart';

class Page37 extends StatefulWidget {
  const Page37({super.key});

  @override
  State<Page37> createState() => Page37State();
}

class Page37State extends State<Page37> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffff7f7),
      body: SafeArea(
        child: Column(
          children: [
            // Bannière "Arrivée à destination"
            Container(
              height: 106.0,
              color: const Color(0xff00654f),
              child: const Center(
                child: Text(
                  'Arrivée à destination',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 25,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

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
              height: 100.0,
              color: Colors.white,
              child: Row(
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


                  Container(
                    margin: const EdgeInsets.only(top: 0.0),
                    child: GestureDetector(
                    onTap: () {
                      Popups.paiementMobile(context);
                    },
                    child:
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
                    ),
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}