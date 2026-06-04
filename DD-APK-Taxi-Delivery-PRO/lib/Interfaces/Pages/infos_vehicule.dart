import 'dart:convert';

import 'package:ddtransfer_test/Interfaces/Pages/Inscription.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page10.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page100.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page12.dart';
import 'package:ddtransfer_test/Interfaces/Pages/register_page.dart';
import 'package:ddtransfer_test/Services/auth_http_request.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:http/http.dart' as http;

import '../../Components/app_text_form_field.dart';
import '../../Constants/Theme.dart';
import '../../Constants/app_constants.dart';
import '../../Models/driver_profile_request.dart';
import '../../Models/user_pro.dart';
import '../../Models/vehicule_request.dart';
import 'Inscription.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InfosVehicule extends StatefulWidget {
  final String token;
  final int userId;

  const InfosVehicule({super.key, required this.token, required this.userId});

  @override
  State<InfosVehicule> createState() => _InfosVehiculeState();
}

enum VehicleType { moto, voiture }


class _InfosVehiculeState extends State<InfosVehicule> {
  final _formKey = GlobalKey<FormState>();

  final marqueController = TextEditingController();
  final modeleController = TextEditingController();
  final anneeController = TextEditingController();
  final numPlaceController = TextEditingController();
  final matriculeController = TextEditingController();
  final couleurController = TextEditingController();
  final assuranceController = TextEditingController();
  final dateEmissionPermisController = TextEditingController();
  final numeroPermisController = TextEditingController();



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

  String get selectedVehicleTypeAsString {
    return _selectedType == VehicleType.moto ? "moto" : "voiture";
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView( // 🔥 OBLIGATOIRE
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Form( // 🔥 OBLIGATOIRE
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                /// TITRE
                const Text(
                  'Informations du véhicule',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 25),


                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  height: 40,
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

                const SizedBox(height: 25),


                _buildField(
                  controller: numeroPermisController,
                  label: "Numero de permis",
                  keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Champ obligatoire";
                      }
                      if (value.length < 12 || value.length > 12) {
                        return "Numero de permis invalide (exactement 12 chiffres!)";
                      }

                      return null;
                    }
                ),

                _buildField(
                  controller: assuranceController,
                  label: "Assurance",
                  keyboardType: TextInputType.text,
                ),

                _buildField(
                  controller: dateEmissionPermisController,
                  label: "Date d'emission",
                  keyboardType: TextInputType.text,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Champ obligatoire";
                    }
                    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
                      return "Format attendu : YYYY-MM-DD";
                    }
                    return null;
                  }
                ),

                /// MARQUE
                _buildField(
                  controller: marqueController,
                  label: "Marque",
                  keyboardType: TextInputType.text,
                ),

                /// MODELE
                _buildField(
                  controller: modeleController,
                  label: "Modèle",
                  keyboardType: TextInputType.text,
                ),

                _buildField(
                  controller: matriculeController,
                  label: "Matricule",
                  keyboardType: TextInputType.text,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Champ obligatoire";
                    }
                    if (!RegExp(r'^[A-Z]{2}-\d{3}-[A-Z]{2}$')
                        .hasMatch(value.toUpperCase())) {
                      return "Format invalide (ex: EY-495-WY)";
                    }
                    return null;
                  },
                ),

                /// ANNEE
                _buildField(
                  controller: anneeController,
                  label: "Année",
                  keyboardType: TextInputType.number,
                ),

                /// NOMBRE DE PLACES
                if (_selectedType == VehicleType.voiture)
                _buildField(
                  controller: numPlaceController,
                  label: "Nombre de places",
                  keyboardType: TextInputType.number,
                ),

                const SizedBox(height: 30),

                /// BOUTON
                SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _submit,
                      // onPressed: () {
                      // Navigator.push(
                      // context,
                      // MaterialPageRoute(
                      // builder: (context) => Page12(),
                      // ),
                      // );
                      // },
                    child: const Text(
                      "Valider",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🔥 CHAMP RÉUTILISABLE
  Widget _buildField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppTextFormField(
        controller: controller,
        labelText: label,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,

        // 🔥 ON UTILISE LE VALIDATOR FOURNI
        validator: validator ??
                (value) =>
            value == null || value.isEmpty ? "Champ obligatoire" : null,
      ),
    );
  }


  /// 🔥 SOUMISSION
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      // Appeler l'API pour créer le profil driver avec véhicule
      // final response = await createDriverProfile();

      final response = await createDriverProfile(
        vehicleType: selectedVehicleTypeAsString,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = json.decode(response.body as String);
        print('✅ Profil créé avec succès: $responseData');

        Get.snackbar(
            "Succès",
            "Profil conducteur et véhicule enregistrés",
            backgroundColor: Colors.green,
            colorText: Colors.white
        );

        // Redirection vers la page suivante
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => Page12()),
        );
      } else {
        final errorData = json.decode(response.body as String);
        print('❌ Erreur API: ${response.body}');
        Get.snackbar(
            "Erreur",
            errorData['detail'] ?? "Impossible de créer le profil",
            backgroundColor: Colors.red,
            colorText: Colors.white
        );
      }
    } catch (e) {
      print('❌ Exception: $e');
      Get.snackbar(
          "Erreur",
          "Une erreur s'est produite",
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    }
  }


  // Future<BasicResponse> createDriverProfile() async {
  //   return await AuthHttpRequest.createDriverProfileApi(
  //     DriverProfileRequest(
  //       numeroPermis: "SN-001",
  //       dateEmissionPermis: "2023-05-10",
  //       assurance: "SONAM",
  //     ),
  //     vehicule: VehiculeRequest(
  //       typeVehicule: "moto",
  //       marque: marqueController.text,
  //       modele: modeleController.text,
  //       nombrePlaces: int.tryParse(numPlaceController.text) ?? 0,
  //       annee: int.tryParse(anneeController.text) ?? 0,
  //       couleur: couleurController.text,
  //       matricule: matriculeController.text
  //     ),
  //   );
  // }

  Future<http.Response> createDriverProfile({
    required String vehicleType,
  }) async {
    final url = Uri.parse('${AppConstants.deliveryUrl}/driver/profile/');

    final data = {
      "numeroPermis": numeroPermisController.text,
      "dateEmissionPermis": dateEmissionPermisController.text,
      "assurance": assuranceController.text,
      "vehicule": {
        "typeVehicule": vehicleType,
        "marque": marqueController.text,
        "modele": modeleController.text,
        "annee": int.tryParse(anneeController.text),
        "nombrePlaces": int.tryParse(numPlaceController.text),
        "matricule": matriculeController.text,
        "couleur": couleurController.text,
      }
    };

    print('📦 Données envoyées: ${json.encode(data)}');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Token ${widget.token}',
        'Content-Type': 'application/json',
      },
      body: json.encode(data),
    );

    print('📥 Status: ${response.statusCode}');
    print('📥 Body: ${response.body}');

    return response;
  }


}


class AppTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;

  const AppTextFormField({
    super.key,
    required this.controller,
    required this.labelText,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      textCapitalization: TextCapitalization.characters, // utile pour matricule

      decoration: InputDecoration(
        labelText: labelText,

        // ✅ BORDURE NORMALE
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.grey),
        ),

        // ✅ BORDURE FOCUS
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),

        // 🔴 BORDURE ERREUR
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),

        // 🔴 BORDURE ERREUR + FOCUS
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
    );
  }
}
