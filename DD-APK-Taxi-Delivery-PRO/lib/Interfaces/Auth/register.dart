

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../Components/button.dart';
import '../../Constants/Theme.dart';
import '../../Models/Dto/UserDtoLogin.dart';
import '../../Models/user.dart';
import '../../Services/AuthService.dart';
import '../../Services/Navigators/navigator.dart';
import 'package:logger/logger.dart';

import '../main_layout.dart';
import 'login.dart';
// import '../Ecommerce/EKYC/photo_profil.dart';
// import '../Ecommerce/EKYC/upload.dart';


class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  var logger = Logger();

  final FocusNode _focusNodeEmail = FocusNode();
  final FocusNode _focusNodePassword = FocusNode();
  final FocusNode _focusNodeConfirmPassword = FocusNode();
  final FocusNode _focusNodeLastname = FocusNode();
  final FocusNode _focusNodeTelephone = FocusNode();
  final FocusNode _focusNodeGender = FocusNode();

  final TextEditingController _controllerLastname = TextEditingController();
  final TextEditingController _controllerFirstName = TextEditingController();
  final TextEditingController _controllerEmail = TextEditingController();
  final TextEditingController _controllerPassword = TextEditingController();
  final TextEditingController _controllerTelephone = TextEditingController();
  final TextEditingController _controllerGender = TextEditingController();
  final TextEditingController _controllerConFirmPassword =
  TextEditingController();
  bool isRegistering = false;
  bool _obscurePassword = true;
  var isAnyMessageOrError = "";
  String? _currentSelectedGender;
  final Box _boxLogin = Hive.box("login");
  final Box _boxAccount = Hive.box("account_data");
  User generateUserObject() {
    String email = _controllerEmail.text;
    String password = _controllerPassword.text;
    String firstName = _controllerFirstName.text;
    String lastName = _controllerLastname.text;
    String gender = _controllerGender.text;
    String phoneNumber = _controllerTelephone.text;
    String confirmPassword = _controllerConFirmPassword.text;

    User u = User(
      email: email,
      password: password,
      first_name: firstName,
      last_name: lastName,
      gender: gender,
      phone_number: phoneNumber,
      password2: confirmPassword,
    );

    return u;
  }
  register() async {
    print("Registering user...");
    User u = generateUserObject();
    var response = await AuthService.register(u);
    print("Register response: ${response.body}");

    if (response.statusCode == 201) {
      print("User registered successfully. Proceeding to login...");
      login(u.email, u.password);
    }
  }

  login(email, password) async {
    print("Attempting login...");
    UserDtoLogin u = UserDtoLogin(email: email, password: password);
    var response = await AuthService.login(u);

    if (response != null && response.statusCode == 200) {
      print("Login successful: ${response.body}");
      Navigators.navigateToRoute(context, MainLayout());
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.bgColorScreen,
        title: Text(
          "Creation de votre compte",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop(); // Go back when the button is pressed
          },
        ),
      ),
      backgroundColor: ArgonColors.bgColorScreen,
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Text(
                "Inscription",
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 10),
              Text(
                "Créer un compte",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _controllerFirstName,
                keyboardType: TextInputType.name,
                decoration: InputDecoration(
                  labelText: "Prénom",
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Veuillez saisir votre  prénom.";
                  }
                  if (value.length > 20) {
                    return "Valeur saisit trop long";
                  }

                  return null;
                },
                onEditingComplete: () => _focusNodeEmail.requestFocus(),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _controllerLastname,
                keyboardType: TextInputType.name,
                decoration: InputDecoration(
                  labelText: "Nom",
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Veuillez saisir votre nom .";
                  }
                  if (value.length > 15) {
                    return "Valeur saisit trop long";
                  }

                  return null;
                },
                onEditingComplete: () => _focusNodeEmail.requestFocus(),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _controllerTelephone,
                keyboardType: TextInputType.name,
                decoration: InputDecoration(
                  labelText: "Téléphone ",
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Veuillez saisir votre numéro de Téléphone .";
                  }
                  // Regular expression to match 9 digits starting with 77, 76, 75, or 78
                  RegExp regex = RegExp(r"^(77|76|75|78)\d{7}$");

                  if (!regex.hasMatch(value)) {
                    return "Numéro de téléphone invalide.";
                  }

                  return null;
                },
                onEditingComplete: () => _focusNodeEmail.requestFocus(),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                dropdownColor: ArgonColors.bgColorScreen,
                value: _currentSelectedGender,
                items: [
                  DropdownMenuItem<String>(
                    value: '1',
                    child: Text('Homme'),
                  ),
                  DropdownMenuItem<String>(
                    value: '2',
                    child: Text('Femme'),
                  ),
                  DropdownMenuItem<String>(
                    value: '3',
                    child: Text('Autre'),
                  ),
                ],
                decoration: InputDecoration(
                  labelText: 'Genre',
                  border: OutlineInputBorder(),
                ),
                onChanged: (String? newValue) {
                  setState(() {
                    _currentSelectedGender = newValue;
                    _controllerGender.text = newValue ?? "";
                  });
                },
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez sélectionner votre genre.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _controllerEmail,
                focusNode: _focusNodeEmail,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: "Email",
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Veuillez saisir votre email.";
                  } else if (!(value.contains('@') && value.contains('.'))) {
                    return "Email invalide.";
                  }
                  return null;
                },
                onEditingComplete: () => _focusNodePassword.requestFocus(),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _controllerPassword,
                obscureText: _obscurePassword,
                focusNode: _focusNodePassword,
                keyboardType: TextInputType.visiblePassword,
                decoration: InputDecoration(
                  labelText: "Mots de passe",
                  prefixIcon: const Icon(Icons.password_outlined),
                  suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: _obscurePassword
                          ? const Icon(Icons.visibility_outlined)
                          : const Icon(Icons.visibility_off_outlined)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Veuillez saisir votre mots de passe.";
                  } else if (value.length < 8) {
                    return "Le mots de passe doit contenir au moins 8 caractéres.";
                  }
                  return null;
                },
                onEditingComplete: () =>
                    _focusNodeConfirmPassword.requestFocus(),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _controllerConFirmPassword,
                obscureText: _obscurePassword,
                focusNode: _focusNodeConfirmPassword,
                keyboardType: TextInputType.visiblePassword,
                decoration: InputDecoration(
                  labelText: "Confirmez votre mots de passe",
                  prefixIcon: const Icon(Icons.password_outlined),
                  suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: _obscurePassword
                          ? const Icon(Icons.visibility_outlined)
                          : const Icon(Icons.visibility_off_outlined)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Veillez saisir votre mots de passe.";
                  } else if (value != _controllerPassword.text) {
                    return "Le mots de passe ne correspondent pas.";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        // Expanded(
                        //   child: TextButton(
                        //     onPressed: () {
                        //       _formKey.currentState?.reset();
                        //       Navigator.push(
                        //         context,
                        //         MaterialPageRoute(
                        //           builder: (context) => const Upload(),
                        //         ),
                        //       );
                        //     },
                        //     child: Text(
                        //       "Téléchargez votre passeport ou CNI",
                        //
                        //       style: TextStyle(color: ArgonColors.label, fontSize: 13,),
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                  CustomButton(
                    isLoading: isRegistering,
                    text: "S'inscrire",
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        setState(() {
                          isRegistering = true;
                        });
                        register();

                        Navigator.pop(context); // fermer LoginPage

                        // _formKey.currentState?.reset();
                      }
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                            "Vous-avez déjà un compte ?",
                            style: TextStyle(color: Colors.black, fontSize: 11)
                        ),
                      ),
                      TextButton(
                        onPressed: () => {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Login(),
                            ),
                          )
                        },
                        child: const Text("Se connecter",
                            style: TextStyle(color: ArgonColors.label, fontSize: 11)),
                      ),


                    ],
                  ),

                  // const SizedBox(height: 10),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
