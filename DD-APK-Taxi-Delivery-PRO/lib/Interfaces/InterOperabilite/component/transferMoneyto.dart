
import 'package:flutter/material.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_native_contact_picker/model/contact.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../../../Components/app_text_form_field.dart';
import '../../../Components/button.dart';
import '../../../Components/get_bottom_sheet.dart';
import '../../../Constants/Theme.dart';
import '../../../Constants/app_constants.dart';
import '../../../Constants/style.dart';
import '../../../Http_Request/http_request.dart';
import '../../../Models/Dto/InterOp.dart';
import '../../../Shared_Configs/shared_config.dart';
import '../../../ThemeChanger/ThemeChanger.dart';
import 'mainComponents.dart';


class TransferMoneyTo extends StatefulWidget {
  final ServiceModel serviceModel;
  final List<ServiceModel> listService;
  const TransferMoneyTo({super.key, required this.serviceModel, required this.listService});

  @override
  State<TransferMoneyTo> createState() => _TransferMoneyToState();
}

class _TransferMoneyToState extends State<TransferMoneyTo> {
  ServiceModel? _selectedReceiverService; // Dynamic receiver selection
  final theme = Get.put(ThemeChanger()).theme.value;
  late TextEditingController numController;
  late TextEditingController receiverNumController;
  late TextEditingController moneyController;
  late TextEditingController receiverFirstNameController;
  late TextEditingController receiverLastNameController;
  final _formKey = GlobalKey<FormState>();
  final logger = Logger();
  final bool _receiverSelected = false; // Variable pour suivre l'état
  Contact? _contact;
  bool isDarkMode = Get.put(ThemeChanger()).theme.value;
  late Color color;
  List<ServiceModel> _listService = [];
  ServiceModel? _selectedService;


  String mapOperatorId(String operatorId) {
    switch (operatorId) {
      case 'dd':
        return 'ddbank';
    // ajoutez d'autres mappings si besoin
      default:
        return operatorId;
    }
  }

  Future<void> _processTransaction() async {
    if (_formKey.currentState?.validate() ?? false) {
      // 1) Récupérer l'ID brut des opérateurs (en minuscules + trim)
      final senderOperatorRaw = widget.serviceModel.id.toLowerCase().trim();
      final receiverOperatorRaw = _selectedService?.id.toLowerCase().trim() ?? "";

      // 2) Mapper si nécessaire (ex: 'dd' -> 'ddbank')
      final senderOperator = mapOperatorId(senderOperatorRaw);
      final receiverOperator = mapOperatorId(receiverOperatorRaw);

      // Petite trace pour debug
      Logger().i(
          "senderOperatorRaw=$senderOperatorRaw => $senderOperator, "
              "receiverOperatorRaw=$receiverOperatorRaw => $receiverOperator"
      );

      // 3) Vérifier qu'on a bien sélectionné un récepteur
      if (receiverOperator.isEmpty) {
        Get.snackbar("Erreur", "Veuillez sélectionner un service récepteur.");
        return;
      }

      // 4) Construire le transactionType via des cas spéciaux ou fallback
      String transactionType;
      if (senderOperator == 'wave' && receiverOperator == 'ddbank') {
        // wave -> dd => wave-to-ddbank
        transactionType = 'wave-to-ddbank';
      } else if (senderOperator == 'ddbank' && receiverOperator == 'wave') {
        // dd -> wave => ddbank-to-wave
        transactionType = 'ddbank-to-wave';
      } else if (senderOperator == 'ddbank' && receiverOperator == 'om') {
        transactionType = 'ddbank-to-om';
      } else if (senderOperator == 'om' && receiverOperator == 'ddbank') {
        transactionType = 'om-to-ddbank';
      } else {
        // fallback
        transactionType = "$senderOperator-to-$receiverOperator";
      }

      // 5) Vérifier que transactionType existe dans ApiService.endpoints
      final endpoint = ApiService.endpoints[transactionType];
      if (endpoint == null) {
        Logger().e("Type de transaction invalide : $transactionType");
        Get.snackbar("Erreur", "Type de transaction invalide : $transactionType");
        return;
      }

      // 6) Construire la data
      final data = {

        "sender_number": numController.text,
        "amount": moneyController.text,
        "receiver_number": receiverNumController.text,
        "prenom_recepteur": receiverFirstNameController.text,
        "nom_recepteur": receiverLastNameController.text,
        "operateur_envoyeur": widget.serviceModel.libelle,
        "operateur_recepteur": _selectedService?.libelle,
      };

      Logger().i("Données envoyées : $data");
      Logger().i("Transaction Type : $transactionType");
      print("URL utilisée : ${SharedConfig.BASE_URL}$endpoint");

      try {
        // 7) Appel API
        final response = await ApiService.initiateTransfer(
          transactionType: transactionType,
          senderNumber: numController.text,
          receiverNumber: receiverNumController.text,
          amount: double.parse(moneyController.text),
        );

        // 8) Gérer la réponse
        if (response.statusCode == 200) {
          Get.snackbar("Succès", "Transaction réussie !");
        } else {
          Logger().e("Erreur du backend : ${response.body}");
          Get.snackbar("Erreur", "Échec de la transaction : ${response.body}");
        }
      } catch (e) {
        Logger().e("Erreur réseau : $e");
        Get.snackbar("Erreur réseau", e.toString());
      }
    }
  }




  @override
  void initState() {
    super.initState();
    numController = TextEditingController();
    moneyController = TextEditingController();
    receiverNumController = TextEditingController();
    receiverFirstNameController = TextEditingController(); // Ajouter ceci
    receiverLastNameController = TextEditingController(); // Ajouter ceci
    color = isDarkMode ? ArgonColors.white : ArgonColors.sombrelIght;

    _listService = widget.listService.where((service) => !service.isTheChosenOne).toList();

    for (ServiceModel service in widget.listService) {
      Logger().e(service.isTheChosenOne);
    }
  }

  String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return "Veuillez saisir votre numéro de téléphone";
    } else if (!AppConstants.numRegex.hasMatch(value)) {
      return "Numéro de téléphone invalide";
    }
    return null;
  }

  String? validateMoneyAmount(String? value) {
    if (value == null || value.isEmpty) {
      return "Veuillez saisir le montant à envoyer";
    } else if (AppConstants.moneyMin > int.parse(value)) {
      return "Montant invalide. Le montant minimum est 5 francs";
    }
    return null;
  }
  @override
  void dispose() {
    numController.dispose();
    moneyController.dispose();
    receiverNumController.dispose();
    receiverFirstNameController.dispose(); // Libérer les ressources
    receiverLastNameController.dispose(); // Libérer les ressources
    super.dispose();
  }
  Future<void> _pickContact() async {
    final FlutterNativeContactPicker contactPicker = FlutterNativeContactPicker();
    final Contact? contact = await contactPicker.selectContact();
    if (contact != null && contact.phoneNumbers != null && contact.phoneNumbers!.isNotEmpty) {
      setState(() {
        numController.text = contact.phoneNumbers!.first.replaceAll(' ', '');
        _formKey.currentState?.validate();
      });
    }
  }

  Widget _displayAvailableService() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
      itemCount: _listService.length,
      itemBuilder: (BuildContext context, int index) {
        ServiceModel service = _listService[index];
        return InkWell(
          onTap: () {
            Get.back();
            setState(() {
              _selectedService = service;
            });
          },
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: serviceCard(service),
            ),
          ),
        );
      },
    );
  }

  Widget _receiverForm() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            serviceCard(_selectedService!),

            const SizedBox(width: 86.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // AppTextFormField(
                  //   hintText: "Saisir le numéro de téléphone du destinataire",
                  //   suffixIcon: InkWell(
                  //     onTap: _pickContact,
                  //     child: const Icon(FontAwesomeIcons.addressBook),
                  //   ),
                  //   textInputAction: TextInputAction.done,
                  //   labelText: "Numéro",
                  //   keyboardType: TextInputType.number,
                  //   controller: receiverNumController,
                  //   validator: validatePhoneNumber,
                  //   onChanged: (value) {
                  //     _formKey.currentState?.validate();
                  //   },
                  // ),

                  TextFormField(
                    controller: numController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: validatePhoneNumber,
                    style: const TextStyle(color: Colors.white), // Texte saisi en blanc
                    decoration: InputDecoration(
                      labelText: "Numéro",
                      labelStyle: const TextStyle(color: Colors.white), // Label en blanc
                      hintText: "Saisir le numéro de téléphone du destinataire",
                      hintStyle: const TextStyle(color: Colors.white), // Hint en blanc
                      suffixIcon: InkWell(
                        onTap: _pickContact,
                        child: const Icon(FontAwesomeIcons.addressBook, color: Colors.white), // Icône en blanc
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    "Opérateur : ${_selectedService?.libelle ?? 'Non sélectionné'}",
                    style: textStyleImportant.copyWith(
                      // color: theme ? ArgonColors.white : ArgonColors.sombre,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16.0),
        // AppTextFormField(
        //   hintText: "Saisir le prénom du destinataire",
        //   labelText: "Prénom",
        //   textInputAction: TextInputAction.next,
        //   keyboardType: TextInputType.text,
        //   controller: receiverFirstNameController,
        //   validator: (value) {
        //     if (value == null || value.isEmpty) {
        //       return "Veuillez saisir le prénom";
        //     }
        //     return null;
        //   },
        // ),
        TextFormField(
          controller: receiverFirstNameController,
          // validator: validateMoneyAmount,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Veuillez saisir le nom";
            }
            return null;
          },
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          style: TextStyle(color: Colors.white), // Texte saisi en blanc
          decoration: InputDecoration(
            labelText: 'Prénom',
            labelStyle: TextStyle(color: Colors.white), // Label en blanc
            hintText: 'Saisir le prénom du destinataire',
            hintStyle: TextStyle(color: Colors.white), // Hint en blanc
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            // suffixIcon: const Icon(
            //    FontAwesomeIcons.moneyBillTransfer,
            //   color: Colors.white, // Icône en blanc
            // ),
          ),

        ),
        const SizedBox(height: 16.0),

        TextFormField(
          controller: receiverLastNameController,
          // validator: validateMoneyAmount,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Veuillez saisir le nom";
            }
            return null;
          },
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          style: TextStyle(color: Colors.white), // Texte saisi en blanc
          decoration: InputDecoration(
            labelText: 'Nom',
            labelStyle: TextStyle(color: Colors.white), // Label en blanc
            hintText: 'Saisir le nom du destinataire',
            hintStyle: TextStyle(color: Colors.white), // Hint en blanc
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            // suffixIcon: const Icon(
            //    FontAwesomeIcons.moneyBillTransfer,
            //   color: Colors.white, // Icône en blanc
            // ),
          ),

        ),

        const SizedBox(height: 46.0),
        SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _processTransaction,
          child: const Text(
            "Valider",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff429d74),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        ),
      ],
    );
  }



  @override
  Widget build(BuildContext context) {
    return Theme(
      data: theme ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          centerTitle: true,
          title: const Text("Services",style: TextStyle(color: Colors.white) ),
          leading: BackButton(color: Colors.white),
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xffed3b49),
                Color(0xFF1e1e1e),
              ],
            ),
          ),
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView( // Use SingleChildScrollView if content overflows
              padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 64.0),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(
                      "Envoyeur",
                      // style: textStyleImportant.copyWith(
                      //   color: theme ? ArgonColors.white : ArgonColors.sombrelIght,
                      // ),
                      style: TextStyle(color: Colors.white)
                    ),
                  ),
                  Row(
                    children: [
                      serviceCard(widget.serviceModel),
                      const SizedBox(width: 16.0),
                      // Expanded(
                      //   child: AppTextFormField(
                      //     hintText: "Saisir votre numéro de téléphone",
                      //     suffixIcon: InkWell(
                      //       onTap: _pickContact,
                      //       child: const Icon(FontAwesomeIcons.addressBook),
                      //     ),
                      //     textInputAction: TextInputAction.next,
                      //     labelText: "Numéro",
                      //     keyboardType: TextInputType.number,
                      //     controller: numController,
                      //     validator: validatePhoneNumber,
                      //   ),
                      // )
                      Expanded(
                        child: TextFormField(
                          controller: numController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          validator: validatePhoneNumber,
                          style: const TextStyle(color: Colors.white), // Texte saisi en blanc
                          decoration: InputDecoration(
                            labelText: "Numéro",
                            labelStyle: const TextStyle(color: Colors.white), // Label en blanc
                            hintText: "Saisir votre numéro de téléphone",
                            hintStyle: const TextStyle(color: Colors.white), // Hint en blanc
                            suffixIcon: InkWell(
                              onTap: _pickContact,
                              child: const Icon(FontAwesomeIcons.addressBook, color: Colors.white), // Icône en blanc
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.white),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.white, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                        ),
                      ),
                      ),

                    ],
                  ),
                  const SizedBox(height: 16.0),
                  // AppTextFormField(
                  //   hintText: "Saisir le montant à envoyer",
                  //   suffixIcon: const Icon(FontAwesomeIcons.moneyBillTransfer),
                  //   textInputAction: TextInputAction.done,
                  //   labelText: "Montant",
                  //   keyboardType: TextInputType.number,
                  //   controller: moneyController,
                  //   validator: validateMoneyAmount,
                  // ),

                  TextFormField(
                    controller: moneyController,
                    validator: validateMoneyAmount,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    style: TextStyle(color: Colors.white), // Texte saisi en blanc
                    decoration: InputDecoration(
                      labelText: 'Montant',
                      labelStyle: TextStyle(color: Colors.white), // Label en blanc
                      hintText: 'Saisir le montant à envoyer',
                      hintStyle: TextStyle(color: Colors.white), // Hint en blanc
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: const Icon(
                        FontAwesomeIcons.moneyBillTransfer,
                        color: Colors.white, // Icône en blanc
                      ),
                    ),
                  ),

                  const SizedBox(height: 30.0),

                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        // Show the bottom sheet for service selection
                        GetBottomSheet().showGetBottomSheet(
                          _displayAvailableService(),
                          text: "Services disponibles",
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.withOpacity(0.3), // Fond gris transparent
                      foregroundColor: Colors.white, // Couleur du texte
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0, // Retirer l'ombre si besoin
                    ),
                    child: const Text(
                      'Sélectionner le récepteur',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),

                  const SizedBox(height: 16.0),
                  // Include _receiverForm in the widget tree
                  if (_selectedService != null) ...[
                    const SizedBox(height: 20.0),
                    Text(
                        "Récepteur",
                      style: textStyleImportant.copyWith(
                        // color: theme ? ArgonColors.white : ArgonColors.sombrelIght,
                        color: Colors.white,
                      ),
                    ),
                    _receiverForm(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

}
