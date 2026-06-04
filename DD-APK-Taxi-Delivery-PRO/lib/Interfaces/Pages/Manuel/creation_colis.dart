import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;

import '../../../Constants/app_constants.dart';
import '../../../Models/taxiClient/colis.dart';
import '../../../Models/taxiClient/livraison.dart';


class CreationColis extends StatefulWidget {

  final Colis? coli;
  final Livraison? livraison;

  const CreationColis({super.key, this.coli, this.livraison});

  @override
  State<CreationColis> createState() => CreationColisState();
}

class CreationColisState extends State<CreationColis> {

  bool isLoading = true;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nomClientController = TextEditingController();
  final TextEditingController _modePController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _departController = TextEditingController();
  final TextEditingController _arriveeController = TextEditingController();

  Box? loginBox;


  Future<void> createColi() async {
    setState(() => isLoading = true);

    try {
      final token = loginBox?.get("token", defaultValue: "");

      if (token == null) {
        print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
        return;
      }

      debugPrint("   000000000000000000000    :     $token");
      var url = "${AppConstants.deliveryUrl}/create-colis/";
      var uri = Uri.parse(url);

      print("📡 REQUEST URL: $url");

      var request = http.MultipartRequest("POST", uri);
      request.headers['Authorization'] = 'Token $token';

      // 🔍 Debug des headers
      print("📄 HEADERS: ${request.headers}");

      // 🔍 Champs texte
      request.fields['clientName'] = _nomClientController.text.trim();
      request.fields['modePaiement'] = _modePController.text.trim();
      request.fields['amount'] = _amountController.text.trim();
      request.fields['start'] = _departController.text.trim();
      request.fields['end'] = _arriveeController.text.trim();
      request.fields['courseType'] = "Livraison";

      // request.fields['is_active'] = 'true';
      // request.fields['position'] = position;

      print("📝 FIELDS envoyés : ${request.fields}");

      print("⏳ Envoi de la requête...");
      var response = await request.send();

      final respStr = await response.stream.bytesToString();
      print("📦 RESPONSE CODE: ${response.statusCode}");
      print("📄 RESPONSE BODY: $respStr");

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Coli crée avec succès !"), backgroundColor: Colors.green),
        );

        _formKey.currentState?.reset();
        _nomClientController.clear();
        _amountController.clear();
        _modePController.clear();
        _departController.clear();
        _arriveeController.clear();


      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Erreur API (${response.statusCode})"),
            backgroundColor: Colors.red,
          ),
        );
      }

    } catch (e) {
      print("🔥 EXCEPTION: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("⚠️ Erreur réseau : $e"),
          backgroundColor: Colors.orange,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }


  void initState() {
    super.initState();
    initHive();
  }

  Future<void> initHive() async {
    await Hive.initFlutter(); // si Hive n'est pas initialisé globalement
    loginBox = await Hive.openBox("login_data");
    // accountBox = await Hive.openBox("account_data");

    // Maintenant que Hive est prêt, on peut récupérer les courses
    // await _fetchCommandes();

    // await _fetchLivraisons();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("   CREATION DE COLI    "),
        centerTitle: true,
        // backgroundColor: Color(0xfffe7575),
        backgroundColor: Color(0xffed3b49),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [

              const SizedBox(height: 26),

              TextFormField(
                controller: _nomClientController,
                decoration: const InputDecoration(
                  labelText: "Nom du Client ",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value!.isEmpty ? "Veuillez entrer le nom du Client" : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _modePController,
                decoration: const InputDecoration(
                  labelText: "mode de paiement ",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value!.isEmpty ? "Veuillez entrer le mode de paiement" : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: "montant ",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value!.isEmpty ? "Veuillez entrer le montant" : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _departController,
                decoration: const InputDecoration(
                  labelText: "depart ",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value!.isEmpty ? "Veuillez entrer le lieu de depart'" : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _arriveeController,
                decoration: const InputDecoration(
                  labelText: "arrivee ",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value!.isEmpty ? "Veuillez entrer le lieu d'arrivee" : null,
              ),

              const SizedBox(height: 16),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Color(0xffed3b49),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () async {
                  await createColi();
                },
                child: const Text(
                  "Confirmer",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

}