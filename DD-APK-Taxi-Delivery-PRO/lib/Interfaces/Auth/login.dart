import 'dart:convert';

// import 'package:ddtransfer_test/Interfaces/Ecommerce/commandes.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/ecommerce_home.dart';
// import 'package:ddtransfer_test/Interfaces/Transfer/Operations/depot.dart';
// import 'package:ddtransfer_test/Interfaces/Transfer/transfer_home.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Components/button.dart';
import '../../Constants/Theme.dart';
import '../../Models/Dto/UserDtoLogin.dart';
import '../../Services/AuthService.dart';
import '../../Services/Navigators/navigator.dart';
import '../Pages/Page3.dart';
import '../main_layout.dart';
import './register.dart';
// import '../Ecommerce/EKYC/upload.dart';


class Login extends StatefulWidget {

  final VoidCallback? onLoginSuccess;

  const Login({
    super.key, this.onLoginSuccess
  });

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  var email = "";
  var password = "";
  bool isLogin = false;
  var isAnyError = "";
  final FocusNode _focusNodePassword = FocusNode();
  final TextEditingController _controllerUsername = TextEditingController();
  final TextEditingController _controllerPassword = TextEditingController();

  bool _obscurePassword = true;
  final Box _boxLogin = Hive.box("login");

  var isLoading = false;

  login() async {
    FocusScope.of(context).unfocus();

    UserDtoLogin u = UserDtoLogin(email: email, password: password);

    try {
      setState(() {
        isLogin = true;
      });

      var response = await AuthService.login(u);

      // Check if the response is null
      if (response == null) {
        setState(() {
          isAnyError = "Une erreur s'est produite. Veuillez réessayer.";
        });
        return;
      }

      // Use null-aware operators for accessing properties
      if (response.statusCode == 200) {
        var responseJson = jsonDecode(utf8.decode(response.bodyBytes ?? []));
        var user = responseJson['user'];
        var token = responseJson['token']; // Extract the token

        // Print the token
        print("Token: $token");

        await _boxLogin.putAll({
          'password': password,
          'token': token,
          'last_login': DateTime.now().toIso8601String()
        });


        // ⚡ Ici ton appel API backend pour récupérer le token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("authToken", "MON_TOKEN"); // exemple

        // ✅ Appeler le callback si défini
        if (widget.onLoginSuccess != null) {
          widget.onLoginSuccess!();
        }

        if (user["userType"] == "client") {
          // Navigators.navigateToRoute(context, MainLayout());

          // Navigator.pop(context);

          // Get.back(); // ferme la page de login proprement

          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            // Si aucune route à fermer, redirige manuellement où tu veux
            Get.offAll(() => Page3());
          }

        }
      } else if (response.statusCode == 403) {
        final scaffoldContext = ScaffoldMessenger.of(context);
        scaffoldContext.showSnackBar(
          const SnackBar(
            content: Text("Vous n'êtes pas autorisé à utiliser cette application."),
          ),
        );
      } else {
        setState(() {
          isAnyError = "Une erreur s'est produite. Veuillez réessayer.";
        });

        if (response.statusCode == 401) {
          isAnyError = "Votre compte est ou a été désactivé.";
        } else if (response.statusCode == 400) {
          var responseJson = jsonDecode(response.body ?? "{}");

          if (responseJson['non_field_errors'] != null) {
            isAnyError = "Email et/ou mot de passe incorrect.";
          }
        } else if (response.statusCode == 404) {
          isAnyError = response.body ?? "Ressource introuvable.";
        }
      }
    } catch (e) {
      setState(() {
        isAnyError = "Une erreur s'est produite. Veuillez réessayer.";
      });
    } finally {
      setState(() {
        isLogin = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor:Color(0xffed3b49), // important pour voir le gradient
      body: Container(
        width: double.infinity, //important
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xffed3b49), // rouge en haut
              Color(0xFF1e1e1e), // noir en bas
            ],
          ),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            // padding: const EdgeInsets.all(20.0),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 30),
                ClipRRect(
                  borderRadius: BorderRadius.circular(50.0),
                  child: Image.asset(
                    "assets/imgs/logo.png",
                    width: 80.0,
                    height: 80.0,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 5),
                SizedBox(height: 40),
                Text(
                  "Bienvenue",
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  "Se connecter à mon compte",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 60),
                TextFormField(
                  controller: _controllerUsername,
                  keyboardType:
                      TextInputType.emailAddress,
                       style: TextStyle(color: Colors.white), // Use email address type
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.transparent, // Fond transparent
                    labelText: 'Email',
                    labelStyle: TextStyle(color: Colors.white), // Label en blanc
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white), // Bordure blanche
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white, width: 2), // Bordure active blanche
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  onEditingComplete: () => _focusNodePassword.requestFocus(),
                  onChanged: (value) {
                    email =
                        value; // Update the email variable as the user types
                  },
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return "Veuillez saisir votre email.";
                    }
                    if (!RegExp(
                            r'^.+@[a-zA-Z]+\.{1}[a-zA-Z]+(\.{0,1}[a-zA-Z]+)$')
                        .hasMatch(value)) {
                      return 'Saisir un email valide.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _controllerPassword,
                  focusNode: _focusNodePassword,
                  obscureText: _obscurePassword,
                  keyboardType:
                    TextInputType.visiblePassword,
                    style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.transparent,
                    labelText: "Mots de passe",
                    labelStyle: TextStyle(color: Colors.white), // Label en blanc
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white), // Bordure blanche
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white, width: 2), // Bordure active blanche
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(
                        Icons.password_outlined,
                      color: Colors.white,
                    ),
                    suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                          // Navigators.navigateToRoute(context, MainLayout());

                        },
                        icon: _obscurePassword
                            ? const Icon(Icons.visibility_outlined,color: Colors.white)
                            : const Icon(Icons.visibility_off_outlined,
                          color: Colors.white,
                        )),

                    // border: OutlineInputBorder(
                    //   borderRadius: BorderRadius.circular(10),
                    // ),
                    // enabledBorder: OutlineInputBorder(
                    //   borderRadius: BorderRadius.circular(10),
                    // ),
                  ),
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return "Veillez saisir votre mots de passe.";
                    }
                    password = value;

                    return null;
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  isAnyError,
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 10),
                Column(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          login();
                          setState(() {
                            isLogin = true;
                          });
                        }
                        // Navigators.navigateToRoute(context, MainLayout());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white, // fond blanc
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                        elevation: 4,
                      ),
                      // child: ElevatedButton(
                      //   onPressed: login,
                        child: const Text(
                          'Se connecter',
                          style: TextStyle(
                            color: Colors.black, // texte noir
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      // ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              "Vous n'avez pas de compte ?",
                              style: TextStyle(color: Colors.white, fontSize: 12,),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              _formKey.currentState?.reset();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const Signup(),
                                ),
                              );
                            },
                            child: Text(
                              "Créer un compte",

                              style: TextStyle(color: Colors.white, fontSize: 12,),
                            ),
                          ),
                        ],
                      ),
                    )


                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.center,
                    //   children: [
                    //     TextButton(
                    //       onPressed: () {
                    //         _formKey.currentState?.reset();

                    //         Navigator.push(
                    //           context,
                    //           MaterialPageRoute(
                    //             builder: (context) {
                    //               return const Active_Account();
                    //             },
                    //           ),
                    //         );
                    //       },
                    //       child: const Text("Activer votre compte."),
                    //     ),
                    //   ],
                    // ),
                    // const SizedBox(height: 10),
                    // Visibility(
                    //   visible: isAnyError
                    //       .isNotEmpty, // Show the widget when anyError is not empty
                    //   child: Column(
                    //     children: [
                    //       const Text("Mots de passe oublié ?"),
                    //       TextButton(
                    //         onPressed: isLoading
                    //             ? null
                    //             : () async {
                    //                 sendResetPassword();
                    //               },
                    //         child: isLoading
                    //             ? CircularProgressIndicator()
                    //             : const Text("Réinitialiser votre mot de passe"),
                    //       ),
                    //     ],
                    //   ),
                    // )
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _focusNodePassword.dispose();
    _controllerUsername.dispose();
    _controllerPassword.dispose();
    super.dispose();
  }
}
