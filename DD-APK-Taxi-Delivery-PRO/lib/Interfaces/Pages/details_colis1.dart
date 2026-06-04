import 'dart:async';

// import 'package:ddtransfer_test/Constants/app_constants.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/Details/detail_produit.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/Widgets/liste_produits.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/navigation_conf.dart';
// import 'package:ddtransfer_test/Models/commande.dart';
// import 'package:ddtransfer_test/Models/reduction.dart';
// import 'package:ddtransfer_test/Models/taxiClient/course.dart';
// import 'package:ddtransfer_test/Models/taxiClient/livraison.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Navigation.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page100.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page11.dart';
import 'package:ddtransfer_test/Models/taxiClient/colis.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart' as loginBox;
import 'dart:convert';

import '../../../Models/produit.dart';
import '../../../Shared_Configs/shared_config.dart';
import 'package:image_picker/image_picker.dart';

import '../../Constants/app_constants.dart';
import '../../Models/commande.dart';
import '../../Models/taxiClient/livraison.dart';
import 'Page10.dart';

class DetailColis1 extends StatefulWidget {
  // final Map<String, dynamic> order;

  int? coliId;
  final Colis? coli;
  final Livraison? livraison;

  Function(String)? onSend;

  DetailColis1({super.key, this.coliId, this.coli, this.livraison, this.onSend});

  @override
  DetailColis1State createState() => DetailColis1State();
}

class DetailColis1State extends State<DetailColis1> {

  final TextEditingController scrollController = TextEditingController();
  final TextEditingController textController = TextEditingController();

  String? lastPosition;
  String? selectedPayment;
  String? commentaire;

  List<Produit> produits = [];
  List<Commande> commandes = [];
  List<Colis> courses = [];
  List<Livraison> livraisons = [];

  Box? loginBox;
  Box? accountBox;

  StreamSubscription<Position>? _positionSubscription;

  final List<String> choixPayments = ['Cash', 'Wave', 'OM', 'Autre'];

  void onSend(String commentaire) {
    print("Commentaire reçu : $commentaire");

    // Exemple : ajouter dans ta livraison
    commentaire = commentaire;

    // ou envoyer vers l'API ici
  }


  final ImagePicker picker = ImagePicker(); // ✅ objet réutilisable
  XFile? selectedImage; // ✅ fichier choisi
  String? selectedFile;

  /// ✅ 3. Prendre une photo avec la caméra
  Future<void> takePhoto( int courseId, String nouveauStatus, String token, String choixPayment, String position, String? commentaire ) async {

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      print("Permissions OK");
    } else {
      print("Permission refusée !");
    }


    if (choixPayment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez sélectionner un moyen de paiement."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      print("📷 Photo prise : ${photo.path}");
      setState(() {
        selectedImage = photo;
      });

      try {
        // Création de la livraison avec le statut demandé
        bool ok = await createLivraison(
          commandeId: courseId,
          status: nouveauStatus, // "livree" ou "canceled"
          choixPayment: choixPayment,
          token: token,
          imageFile: selectedImage,
          position: position,
          commentaire: commentaire ?? "",
        );

        Navigator.pop(context); // ferme loader

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok
                ? "Livraison enregistrée avec succès !"
                : "Erreur lors de la mise à jour."),
            backgroundColor: ok ? Colors.green : Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      } catch (e) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur inattendue : $e"),
            backgroundColor: Colors.red,
          ),
        );
      }

    } else {
      print("❌ Aucune photo prise.");
    }
  }


  Future<void> _fetchColis() async {
    try {
      final box = Hive.box("account_data");
      // final token = box.get("token");
      final token = loginBox?.get("token", defaultValue: "");


      if (token == null) {
        print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
        return;
      }
      // print('token   $token');

      final response = await http.get(
        Uri.parse("${AppConstants.deliveryUrl}/colis/"),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          courses = data.map<Colis>((json) => Colis.fromJson(json)).toList();
        });
        print('courses apres fetch');
        print(courses.length);
      }
    } catch (e) {
      debugPrint("Erreur récupération courses: $e");
    }
  }


  Future<void> _fetchLivraisons() async {
    try {
      final box = Hive.box("account_data");
      // final token = box.get("token");
      final token = loginBox?.get("token", defaultValue: "");


      if (token == null) {
        print('⚠️ Aucun token trouvé. Utilisateur non connecté.');
        return;
      }
      print('token   $token');

      final response = await http.get(
        Uri.parse("${AppConstants.deliveryUrl}/livraison/"),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          livraisons = data.map<Livraison>((json) => Livraison.fromJson(json)).toList();
        });
        print('  ########  livraisons apres fetch');
        print(livraisons.length);

      }
      else {
        debugPrint(' livraisonsnnon recuperees');
      }
    } catch (e) {
      debugPrint("Erreur récupération courses: $e");
    }
  }

  Future<void> getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        lastPosition = "${position.latitude},${position.longitude}";
      });
      print("📍 Position récupérée : $lastPosition");
    } else {
      print("Permission localisation refusée");
    }
  }

  void initState() {
    super.initState();
    // _fetchProduits();
    // _fetchCourses();
    initHive();
    getCurrentLocation();

  }


  // void _handleNewPosition(Position position) {
  //   print('    0000000000000     position   :   $position   000000000000');
  //
  //   // Stocker la position dans la variable _currentPosition
  //   setState(() {
  //     _currentPosition = position;
  //   });
  //
  //   // Sauvegarder dans Hive (optionnel)
  //   _savePositionToHive(position);
  //
  //   // Utiliser la position pour d'autres traitements
  //   _updateMapCamera(position);
  // }

  Future<void> initHive() async {
    await Hive.initFlutter(); // si Hive n'est pas initialisé globalement
    loginBox = await Hive.openBox("login_data");
    accountBox = await Hive.openBox("account_data");

    await _fetchColis();

    await _fetchLivraisons();

    setState(() {}); // si nécessaire pour rafraîchir l'UI
  }


  Future<bool> createLivraison({
    required int commandeId,
    required String status,
    required String choixPayment,
    required String token,
    XFile? imageFile,
    required String position,
    String? commentaire
  }) async {

    final url = Uri.parse("${AppConstants.deliveryUrl}/livraison/create/");

    var request = http.MultipartRequest("POST", url);


    request.headers["Authorization"] = "Token $token";

    request.fields["commande_id"] = commandeId.toString();
    request.fields["status"] = status;
    request.fields["choix_payment"] = choixPayment;
    request.fields["position"] = position;
    if (commentaire != null)
      request.fields["commentaire"] = commentaire;


    // ✅ Ajouter l'image si elle existe
    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath("image", imageFile.path),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 201) {
      print("📦 Livraison créée avec succès !");
      return true;
    } else {
      print("❌ Erreur : ${response.body}");
      return false;
    }
  }


  String capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {

    final token = loginBox?.get("token", defaultValue: "");

    // final List produits = order["products"];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          // "Détails ${order["id"]}",
          "Détails ",
          style: const TextStyle(
              fontFamily: 'Segoe UI',
              color: Colors.white
          ),
        ),
        backgroundColor: Colors.redAccent,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      // body: (courses.isEmpty || livraisons.isEmpty)
      body: (courses.isEmpty)
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // On récupère la commande spécifique
            Builder(
              builder: (context) {

                final course = courses.firstWhere((c) => c.id == widget.coliId,
                  orElse: () => Colis(
                      id: 0,
                      client: 0,
                      start: '',
                      end: '',
                      amount: 0.0,
                      state: ''

                  ),
                );
                debugPrint('############ ${course.toString()}');

                final livraison = livraisons.firstWhere((l) => l.commandeId == widget.coliId,
                  orElse: () => Livraison(
                    id: 0,
                    livreur: 0,
                    livreurNom: '',
                    livreurTelephone: '',
                    choixPayment: '',
                    image: '',
                    position: '',
                    statut: '',
                  ),
                );

                debugPrint('############ ${livraison.toString()}');

                final String statut = (livraison.statut == null || livraison.statut!.isEmpty)
                    ? "En cours"
                    : livraison.statut!;

                // print( '     00000000000000   :       $livraison   ');


                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Row(
                          children: [
                          Icon(Icons.my_location, color: Colors.green[600], size: 22),
                          const SizedBox(width: 8),
                            Text(
                                "Départ: ",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Segoe UI',
                                ),
                            ),
                            Spacer(),
                            Flexible(
                                child: Text(
                                  capitalize(course.start),
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontFamily: 'Segoe UI',
                                  ),
                                ),)
                          ],
                        ),

                            const SizedBox(height: 6),

                         Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.red[500], size: 22),
                            const SizedBox(width: 8),
                            Text(
                              "Arrivée: ",
                              style: const TextStyle(
                                fontSize: 18,
                                fontFamily: 'Segoe UI',),
                            ),
                            Spacer(),
                            Flexible(
                              child: Text(
                                capitalize(course.end ?? ''),
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Segoe UI',
                                ),
                              ),)
                            ],
                         ),

                            const SizedBox(height: 6),
                         Row(
                          children: [
                            Icon(Icons.payments, color: Colors.orange[600], size: 22),
                            const SizedBox(width: 8),
                            Text(
                              "Montant :",
                              style: TextStyle(
                                fontSize: 18,
                                fontFamily: 'Segoe UI',
                              ),
                            ),
                            const SizedBox(width: 70),
                            Flexible(
                              child: Text(
                                "${course.amount} FCFA",
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Segoe UI',
                                ),
                              ),)
                          ],
                         ),

                        const SizedBox(height: 10),
                        // Text(
                        //   "Etat : ${livraison.statut} " ?? "En cours",
                        //   style: const TextStyle(fontSize: 16),
                        // ),

                  Row(
                    children: [
                      Icon(Icons.stacked_line_chart_outlined, color: Colors.orange[600], size: 22),
                      const SizedBox(width: 8),
                      Text(
                        "Etat :",
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Segoe UI',
                        ),
                      ),
                      const SizedBox(width: 146),
                      Text(
                        "$statut",
                        textAlign: TextAlign.end,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Segoe UI',
                            color: statut == "livree"
                                ? Colors.green[600]
                                : statut == "canceled"
                                ? Colors.red
                                : Colors.yellow[600]
                        ),
                      ),
                        ],
                  ),
                        const SizedBox(height: 16),

                        GestureDetector(
                          onTap : (){
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder:(_) => Page100()),
                            );
                          },
                          child: Text(
                            "Voir sur la carte ...",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Segoe UI',
                              color: Colors.red, // pour "en_attente" ou autre
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        const Divider(height: 25),
                        const SizedBox(height: 18),
                        // const SizedBox(height: 10),

                        Text("Selectionnez le moyen de paiement ",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            fontFamily: 'Segoe UI',
                          ),
                        ),

                        const SizedBox(height: 10),

                        DropdownButtonFormField<String>(
                          value: selectedPayment,
                          decoration: const InputDecoration(
                            labelText: "Sélectionnez le moyen de paiement",
                            border: OutlineInputBorder(),
                          ),
                          items: choixPayments.map((payment) {
                            return DropdownMenuItem<String>(
                              value: payment,
                              child: Text(payment),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedPayment = value;
                            });
                            print("CHOIX PAYEMENT CHOISI : $selectedPayment"); // 🔍 Vérification
                          },
                          validator: (value) {
                            if (value == null) {
                              return "Veuillez sélectionner le moyen de paiement.";
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 18),

                        const Divider(height: 25),

                        const SizedBox(height: 20),

                        Text("Ajoutez un commentaire (optionnel)",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            fontFamily: 'Segoe UI',
                          ),
                        ),

                        const SizedBox(height: 5),

                        // ------------------------------
                        //     COMMENTAIRE
                        // ------------------------------
                        Container(
                          padding: const EdgeInsets.all(8),
                          height: 140,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade400),
                          ),

                          child: TextField(
                            controller: textController,
                            minLines: 5,      // minimum height
                            maxLines: 6,     // maximum height
                            keyboardType: TextInputType.multiline,
                            decoration: const InputDecoration(
                              hintText: "Écrire votre commentaire ici...",
                              border: InputBorder.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        Text("Prenez une photo du colis",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            fontFamily: 'Segoe UI',
                          ),
                        ),

                        const SizedBox(height: 25),


                        SizedBox(
                          height: 300, // tu ajustes la hauteur selon ton besoin
                          width: 400,
                          child: GestureDetector(
                            // onTap: takePhoto, // 👉 toute la carte devient cliquable
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(13),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.16),
                                    offset: const Offset(0, 2),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // const SizedBox(height: 80),

                                  SizedBox(
                                    width: 96,
                                    height: 42,

                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xffed3b49),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                      ),
                                      onPressed: () async {
                                        if (lastPosition == null) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text("Patientez… localisation en cours")),
                                          );
                                          return;
                                        }

                                        if (selectedPayment == null) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text("Veuillez choisir un moyen de paiement.")),
                                          );
                                          return;
                                        }

                                        // if (textController.text.trim().isNotEmpty) {
                                        //   widget.onSend!(textController.text.trim());
                                        //   textController.clear();
                                        // }

                                        await takePhoto(
                                            course.id,
                                            "livree",
                                            token,
                                            selectedPayment!,
                                            lastPosition!,
                                            textController.text.trim().isNotEmpty
                                                ? textController.text.trim()
                                                : null
                                          // commentaire
                                        );
                                      },
                                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 36),
                                    ),
                                  ),

                                  const SizedBox(height: 40),

                                  Text(
                                    // selectedImage ?? "image",  // 👉 si fichier choisi = nom, sinon "Upload file"
                                    selectedImage != null ? selectedImage!.name : "Aucune image",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),

                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        const Divider(height: 25),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),

      ),
      // bottomNavigationBar: Navigation.buildMenu(context)

    );
  }
}