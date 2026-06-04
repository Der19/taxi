
import 'package:ddtransfer_test/Interfaces/Pages/Manuel/creation_colis.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Manuel/manage_colis.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../About/about.dart';
import '../profile/profile.dart';
import 'Page10.dart';
import 'Page12.dart';
import 'Page13.dart';
import 'commandes_madjindo.dart';
import 'login_page.dart';

class Navigation {
  // static void showPaymentOptions(BuildContext context) {

  static Future<String?> getUserType() async {
    final box = await Hive.openBox("account_data");
    return box.get("userType");
  }

  static Widget buildBottomBar(BuildContext context) {

    return Container(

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
          // Commande
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Page12(),
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt, size: 26.5, color: Colors.white),
                const SizedBox(height: 4.0),
                const Text(
                  'Commandes',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 11,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Argent
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Page13(),
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.money, size: 27.8, color: Colors.white),
                const SizedBox(height: 4.0),
                const Text(
                  'Argent',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 11,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Chats
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Page10(),
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map_outlined, size: 34.6, color: Colors.white),
                const SizedBox(height: 4.0),
                const Text(
                  'Carte',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 11,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Commandes Madjindo
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CommandesMadjindo(),
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_shipping_outlined, size: 28.0, color: Colors.white),
                const SizedBox(height: 4.0),
                const Text(
                  'Madjindo',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 11,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Profil
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginPage(),
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.login, size: 32.2, color: Colors.white),
                const SizedBox(height: 4.0),
                const Text(
                  'Connexion',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 11,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  static Widget buildMenu(BuildContext context) {
    return FutureBuilder<String?>(
        future: getUserType(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const SizedBox(); // ou un loader
          }

          final userType = snapshot.data;

          return Container(
            margin: const EdgeInsets.only(right: 22.0),
            child: IconButton(
              icon: const Icon(Icons.menu, color: Colors.black),
              onPressed: () async {
                showMenu(
                  context: context,
                  position: const RelativeRect.fromLTRB(1000, 80, 10, 0),
                  // position du menu (ajuste selon ton besoin)
                  items: [
                    PopupMenuItem(
                      value: 'profil',
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (
                                  context) => const ProfilePage(), // Ta page Compte
                            ),
                          );
                        },
                        child: Container(
                          width: 100,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                  color: Colors.grey, width: 0.5),
                            ),
                          ),
                          child: const Text('Profil'),
                        ),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'a propos',
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AboutPage(), // Ta page Compte
                            ),
                          );
                        },
                        child: Container(
                          width: 100, // largeur du menu
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                  color: Colors.grey, width: 0.5), // trait fin
                            ),
                          ),
                          child: const Text('A propos'),
                        ),

                      ),
                    ),

                    if (userType == "manager_colis")
                      PopupMenuItem(
                        value: 'Manager_colis',
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (
                                    context) => const ManageColis(), // Ta page Compte
                              ),
                            );
                          },
                          child: Container(
                            width: 100,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                    color: Colors.grey, width: 0.5),
                              ),
                            ),
                            child: const Text('Manager_colis'),
                          ),
                        ),
                      ),

                    if (userType == "manager_colis")
                      PopupMenuItem(
                        value: 'Creer_colis',
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (
                                    context) => const CreationColis(), // Ta page Compte
                              ),
                            );
                          },
                          child: Container(
                            width: 100,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                    color: Colors.grey, width: 0.5),
                              ),
                            ),
                            child: const Text('Creer_colis'),
                          ),
                        ),
                      ),


                  ],
                  color: Colors.grey[330], // fond gris clair
                ).then((value) {});
              },
            ),
          );
        }
    );
  }

}