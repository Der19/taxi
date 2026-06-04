import 'package:ddtransfer_test/Interfaces/Pages/register_page.dart';

import 'infos_vehicule.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


enum VehicleType { moto, voiture }


class Page8 extends StatefulWidget {
  const Page8({super.key});

  @override
  State<Page8> createState() => Page8State();
}

class Page8State extends State<Page8> {

  VehicleType _selectedType = VehicleType.moto;

  @override
  void initState() {
    super.initState();
    _loadVehicleType();
  }

  // 🔹 Charger depuis le stockage
  Future<void> _loadVehicleType() async {
    final prefs = await SharedPreferences.getInstance();
    final savedType = prefs.getString('vehicle_type');

    if (savedType != null) {
      setState(() {
        _selectedType =
        savedType == 'voiture' ? VehicleType.voiture : VehicleType.moto;
      });
    }
  }

  // 🔹 Sauvegarder
  Future<void> _saveVehicleType(VehicleType type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'vehicle_type',
      type == VehicleType.moto ? 'moto' : 'voiture',
    );
    debugPrint('   type de vehicule choisi  :  $type');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffffffff),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 80),

            const Text(
              'Est ce que vous possédez une moto\nou une voiture ?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xff6d6868),
              ),
            ),

            const SizedBox(height: 30),

            // 🔹 SWITCH CUSTOM
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x7a000000),
                    offset: Offset(0, 3),
                    blurRadius: 6,
                  ),
                ],
                color: Colors.white,
              ),
              child: Stack(
                children: [
                  // Fond animé
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    alignment: _selectedType == VehicleType.moto
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(
                      width: MediaQuery.of(context).size.width / 2 - 40,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0x5e6d6868),
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedType = VehicleType.moto;
                            });
                            _saveVehicleType(VehicleType.moto);
                          },
                          child: const Center(
                            child: Text(
                              'Moto',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Color(0xff6d6868),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedType = VehicleType.voiture;
                            });
                            _saveVehicleType(VehicleType.voiture);
                          },
                          child: const Center(
                            child: Text(
                              'Voiture',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Color(0xff6d6868),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Spacer(),

            // 🔹 Bouton Valider
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 25),
              child: GestureDetector(
                onTap: () {
                  // Tu peux rediriger ici
                  debugPrint(
                    'Type sélectionné : ${_selectedType == VehicleType.moto ? 'moto' : 'voiture'}',
                  );
                },
                child: Container(
                  height: 58,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xffda0202), Color(0xff7b0505)],
                    ),
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: const Center(
                    child: Text(
                      'Valider',
                      style: TextStyle(
                        fontSize: 29,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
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