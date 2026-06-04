import 'Page3.dart';
import 'Page5.dart';
import 'package:flutter/material.dart';

class Page4 extends StatefulWidget {
  const Page4({super.key});

  @override
  State<Page4> createState() => Page4State();
}

class Page4State extends State<Page4> {

  final _formKey = GlobalKey<FormState>();

  final matriculeController = TextEditingController();
  final numeroPermisController = TextEditingController();
  final dateEmissionPermisController = TextEditingController();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffffffff),
        body: SafeArea(
        child: SingleChildScrollView( // 🔥 OBLIGATOIRE
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Form( // 🔥 OBLIGATOIRE
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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


          _buildField(
              controller: numeroPermisController,
              label: "Numero de permis",
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Champ obligatoire";
                }
                if (value.length < 12 || value.length > 12) {
                  return "Numero de permis invalide";
                }

                return null;
              }
          ),


            // Espace avant le bouton
            // Expanded(child: Container()),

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
    ),
        ),
    );
  }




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
