// import 'package:ddtransfer_test/Interfaces/Ecommerce/Paiement_MobileMoney/paiement_choix.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/commandes.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/paiement_carte.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/paiement_scan.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/panier.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/valider_commande1.dart';
// import 'package:ddtransfer_test/Interfaces/Transfer/Operations/depot.dart';
// import 'package:ddtransfer_test/Interfaces/Transfer/Operations/detail_client.dart';
// import 'package:ddtransfer_test/Interfaces/Transfer/Operations/assigner.dart';
// import 'package:ddtransfer_test/Interfaces/Transfer/Operations/verification.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../Constants/Theme.dart';

class Popups {


  static Future<bool?> InsertNum(
      BuildContext context) {

    final TextEditingController _NumberController = TextEditingController();
    final TextEditingController _MontantController = TextEditingController();

    final double screenWidth = MediaQuery.of(context).size.width;

    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: const Color(0xfff9f5ea),
        // Color(0xfff9f5ea)
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                const SizedBox(height: 20),

                Text(
                  'Entrez le numero de téléphone ',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 20),


                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [

                    // Container blanc avec ombre
                    Container(
                      width: screenWidth - 122,
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 60),
                      decoration: BoxDecoration(
                        color: const Color(0xfffffefa),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: const [
                          BoxShadow(
                            // color: Color(0x29000000),
                              color: Color(0x29000000),
                            offset: Offset(0, 7),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Numéro de téléphone centré
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              TextField(
                                controller: _NumberController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center, // Centrer le texte
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  PhoneNumberInputFormatter(), // Utiliser un formateur spécifique pour numéro de téléphone
                                ],
                                maxLength: 11, // 9 chiffres + 2 espaces
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Color(0xff4b4b4b),
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: const InputDecoration(
                                  counterText: "",
                                  border: InputBorder.none,
                                  hintText: "XX XXX XX XX",
                                  hintStyle: TextStyle(color: Colors.grey),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 20),
                                ),
                              ),
                            ],
                          ),
                          // const SizedBox(height: 10),
                          SizedBox(
                            width: 188,
                            height: 1,
                            child: SvgPicture.string(
                              _svg_yek0wg,
                              allowDrawingOutsideViewBox: true,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Bouton "Continuer"
                          GestureDetector(
                            // onTap: () {
                            //   InsertCode(context);
                            //   // Navigator.pop(context);
                            // },
                            onTap: () {
                              // Navigator.of(context).pop(); // ferme InsertNum

                              Navigator.pop(context, true); // ✅ code validé


                              // InsertCode(
                              //   context,
                              //   onSuccess: onFinalSuccess, // ✅ on transmet
                              // );

                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(
                                //       builder: (context) => Depot()
                                //   ),
                                // );
                            },


                            child: Container(
                              width: 185,
                              height: 48,
                              decoration: BoxDecoration(
                                // gradient: const LinearGradient(
                                //   begin: Alignment(-0.777, 0.0),
                                //   end: Alignment(0.883, 0.0),
                                //   colors: [
                                //     // Color(0xff0482b4), Color(0xff72cbff)
                                //     ArgonColors.success, ArgonColors.primary,
                                //   ],
                                //   stops: [0.0, 1.0],
                                // ),
                                color: ArgonColors.primary,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'Continuer',
                                style: TextStyle(
                                  fontFamily: 'Segoe UI',
                                  fontSize: 16,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }




  static Future<bool?> InsertCode(
      BuildContext context ) {

    final TextEditingController _cvvController = TextEditingController();
    final TextEditingController _NumberController = TextEditingController();
    final double screenWidth = MediaQuery.of(context).size.width;

    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: const Color(0xfff9f5ea),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Entrer le code reçu par message',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [

                    // Container blanc avec ombre
                    Container(
                      width: screenWidth - 122,
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 60),
                      decoration: BoxDecoration(
                        color: const Color(0xfffffefa),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x29000000),
                            offset: Offset(0, 7),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          // const SizedBox(height: 20),
                          // Code

                          TextField(
                            controller: _cvvController,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            textAlign: TextAlign.center, // Centrer le texte
                            obscureText: true,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Color(0xff4b4b4b),
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: const InputDecoration(
                              counterText: "",
                              border: InputBorder.none,
                              hintText: "XXXX",
                              hintStyle: TextStyle(color: Colors.white54),
                            ),
                          ),
                          // Ligne séparatrice SVG
                          SizedBox(
                            width: 188,
                            height: 1,
                            child: SvgPicture.string(
                              _svg_yek0wg,
                              allowDrawingOutsideViewBox: true,
                            ),
                          ),


                          const SizedBox(height: 20),
                          // Bouton "Continuer"
                          GestureDetector(

                            onTap: () {
                              Navigator.pop(context, true); // ✅ code validé

                            },
                            child: Container(
                              width: 175,
                              height: 48,
                              decoration: BoxDecoration(
                                // gradient: const LinearGradient(
                                //   begin: Alignment(-0.777, 0.0),
                                //   end: Alignment(0.883, 0.0),
                                //   colors: [
                                //     // Color(0xff0482b4), Color(0xff72cbff)
                                //     ArgonColors.success, ArgonColors.primary,
                                //   ],
                                //   stops: [0.0, 1.0],
                                // ),
                                color: ArgonColors.primary,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'Continuer',
                                style: TextStyle(
                                  fontFamily: 'Segoe UI',
                                  fontSize: 16,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }



  static Future<bool?> depotPopup(
      BuildContext context, {
        required String phone,
        double? amount,
      }) {

    final TextEditingController _numberController =
    TextEditingController(text: phone);

    final TextEditingController _amountController =
    TextEditingController(text: amount != null ? amount.toStringAsFixed(0) : '');

    final double width = MediaQuery.of(context).size.width;

    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: const Color(0xfff9f5ea),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                const SizedBox(height: 10),

                const Text(
                  "Inserez le montant",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                // NUMÉRO
                TextField(
                  controller: _numberController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Numéro de téléphone",
                    prefixIcon: const Icon(Icons.phone),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // MONTANT
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Montant",
                    prefixIcon: const Icon(Icons.money),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // ANNULER
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context, false);
                      },
                      child: const Text(
                        "Annuler",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),

                    // VALIDER
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        if (_numberController.text.isEmpty ||
                            _amountController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Complétez tous les champs")),
                          );
                          return;
                        }
                        Navigator.pop(context, true);
                        // 👉 Retourne les valeurs au caller
                        Navigator.pop(
                          context,
                          {
                            "phone": _numberController.text,
                            "amount": double.tryParse(_amountController.text),
                          },
                        );
                      },
                      child: const Text(
                        "Valider",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }


  static void Success(BuildContext context, String titre) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            // color:
          ),
          // backgroundColor: const Color(0xfff9f5ea),
          backgroundColor: Colors.green,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Text(
                  titre,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 120,
                    ),
                  ],
                ),
                const SizedBox(height: 10),

              ],
            ),
          ),

        );
      },
    );
  }




  static Future<bool?> showValiderPanier(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: const Color(0xfff9f5ea),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Voulez-vous confirmer l\'achat ?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // ✅ Bouton "Oui"
                    _buildPaymentOption(
                      'Oui',
                      width: 57,
                      fontSize: 10,
                      onTap: () {
                        Navigator.pop(context, true); // ✅ retourne "true"
                      },
                    ),

                    // ✅ Bouton "Non"
                    _buildPaymentOption(
                      'Non',
                      width: 57,
                      fontSize: 10,
                      onTap: () {
                        Navigator.pop(context, false); // ✅ retourne "false"
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }





  static Future<String?> paiementMobile(BuildContext context) {
    String? selectedMode;
    String? selectedMobile;

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            Widget radio(bool selected) {
              return Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey),
                  color: selected ? Colors.red : Colors.transparent,
                ),
              );
            }

            Widget option({
              required IconData icon,
              required String label,
              Widget? trailing,
              VoidCallback? onTap,
            }) {
              return InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Icon(icon, color: Colors.red, size: 22),
                      const SizedBox(width: 12),
                      Text(label, style: const TextStyle(fontSize: 13)),
                      const Spacer(),
                      trailing ?? const SizedBox(),
                    ],
                  ),
                ),
              );
            }




            Widget mobileLogo(String asset, String value) {
              final selected = selectedMobile == value;

              return Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedMode = "mobile_money";
                        selectedMobile = value;
                      });
                    },
                    child: Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                          )
                        ],
                        border: Border.all(
                          color: selected ? Colors.red : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Image.asset(asset),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  radio(selected),
                ],
              );
            }




            return Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 320,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Choisissez le mode de paiement",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),

                      /// Livraison
                      option(
                        icon: Icons.local_shipping,
                        label: "Payer à la livraison",
                        trailing: radio(selectedMode == "livraison"),
                        onTap: () => setState(() {
                          selectedMode = "livraison";
                          selectedMobile = null;
                        }),
                      ),

                      /// Carte
                      option(
                        icon: Icons.credit_card,
                        label: "Payer par carte",
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => setState(() {
                          selectedMode = "carte";
                          selectedMobile = null;
                        }),
                      ),

                      /// Mobile money
                      option(
                        icon: Icons.mobile_friendly,
                        label: "Payer par mobile money",
                        trailing: const Icon(Icons.expand_more),
                        onTap: () {
                          setState(() {
                            selectedMode = "mobile_money";
                          });
                        },
                      ),


                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// Ligne "Payer par carte"

                          /// Carte bancaire (visible seulement si "carte" sélectionné)
                          if (selectedMode == "carte")
                            Padding(
                              padding: const EdgeInsets.only(left: 36, top: 10),
                              child: Container(
                                width: 230,
                                height: 135,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3A3A3A),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.wifi, color: Colors.white, size: 18),
                                      const Spacer(),

                                      const Text(
                                        "123 567 764 9074",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          letterSpacing: 1.5,
                                        ),
                                      ),

                                      const SizedBox(height: 12),

                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: const [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "CARD HOLDER",
                                                style: TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 8,
                                                ),
                                              ),
                                              Text(
                                                "AIDA DIOP",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "EXPIRES",
                                                style: TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 8,
                                                ),
                                              ),
                                              Text(
                                                "09/24",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Icon(Icons.circle, color: Colors.red, size: 14),
                                              Icon(Icons.circle, color: Colors.orange, size: 14),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),



                      if (selectedMode == "mobile_money") ...[
                        const SizedBox(height: 12),
                        GridView.count(
                          shrinkWrap: true,
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.9,
                          children: [
                            mobileLogo("assets/imgs/om1.png", "orange"),
                            mobileLogo("assets/imgs/wv.png", "wave"),
                            mobileLogo("assets/imgs/wzl.png", "wizall"),
                            mobileLogo("assets/imgs/ex.png", "emoney"),
                            mobileLogo("assets/imgs/fr1.png", "free"),
                            // mobileLogo("assets/imgs/pay.png", "paydunya"),
                          ],
                        ),
                      ],

                      const SizedBox(height: 20),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: selectedMode == null
                            ? null
                            : () {
                          Navigator.pop(
                            context,
                            selectedMobile ?? selectedMode,
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 24, vertical: 10),
                          child: Text(
                            "Valider",
                            style: TextStyle(fontSize: 16, color: Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }












  static InkWell _buildPaymentOption(String text, {required VoidCallback onTap, double width = 80, double fontSize = 14}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}



class PhoneNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    String newText = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    if (newText.length > 9) {
      newText = newText.substring(0, 9);
    }

    if (newText.length >= 3) {
      newText = '${newText.substring(0, 2)} ${newText.substring(2)}';
    }
    if (newText.length >= 6) {
      newText = '${newText.substring(0, 6)} ${newText.substring(6)}';
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

const String _svg_yek0wg =
    '<svg viewBox="112.5 464.5 188.0 1.0" ><path transform="translate(112.5, 464.5)" d="M 0 0 L 188 0" fill="none" stroke="#d7d7d7" stroke-width="1" stroke-miterlimit="4" stroke-linecap="butt" /></svg>';




