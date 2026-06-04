// import 'package:dd_taxi/models/user.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/TaxiClient/Auth/register_page.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page10.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page12.dart';
import 'package:ddtransfer_test/Interfaces/Pages/infos_vehicule.dart' hide AppTextFormField;
import 'package:ddtransfer_test/Interfaces/Pages/register_page.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Manuel/manage_colis.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

import 'Page3.dart';
import 'vectors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../Components/app_text_form_field.dart';
import '../../../../Constants/app_constants.dart';
import '../../../../Models/user_pro.dart';
import 'auth_cubit.dart';

// import '../../components/app_text_form_field.dart';
// import '../../resources/vectors.dart';
// import '../../utils/extensions.dart';
// import '../../constants/app_colors.dart';
// import '../../constants/app_constants.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  String? userType;

  Box? loginBox;
  Box? accountBox;


  Future<void> initHive() async {
    await Hive.initFlutter(); // Initialisation Hive si pas déjà faite
    await Hive.openBox("login_data");
    await Hive.openBox("account_data");

    loginBox = await Hive.openBox("login_data");
    accountBox = await Hive.openBox("account_data");

    userType = accountBox?.get("userType"); // 👈 clé exacte à vérifier
    // print(accountBox?.toMap());
  }

  @override
  void initState() {
    super.initState();
    initHive(); // ouvre les boxes Hive avant utilisation
    // hasVehicule(token);

  }

  final _formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  bool isObscure = true;


  Future<bool> hasVehicule(String token) async {
    final response = await http.get(
      Uri.parse("${AppConstants.deliveryUrl}/driver/profile/"),
      headers: {
        "Authorization": "Token $token",
        "Content-Type": "application/json",
      },
    );

    debugPrint("PROFILE STATUS: ${response.statusCode}");
    debugPrint("PROFILE BODY: ${response.body}");

    // ❌ Aucun profil → pas de véhicule
    if (response.statusCode == 404) {
      return false;
    }

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["has_vehicle"] == true;
    }

    throw Exception("Erreur récupération profil");
  }

  @override
  Widget build(BuildContext context) {
    final size = context.mediaQuerySize;

    // return  BlocBuilder<AuthCubit, AuthState>(
    //   builder: (context, state) {
    //     //Si connecté  REDIRECTION VERS HOME a travers la methode  navigateToHomePage
    //     if (state is LoginSucess) {
    //       context.read<AuthCubit>().navigateToHomePage(context);
    //     }

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) async {
        if (state is LoginSucess) {
          // ✅ Récupérer le token ET l'ID utilisateur
          final token = state.loginResponse!.token;
          final userId = state.loginResponse!.user.id;
          final userType = state.loginResponse!.user.userType;

          // 3️⃣ Stocker le nouveau token et type
          final loginBox = Hive.box("login_data");
          final accountBox = Hive.box("account_data");
          await loginBox.put("token", token);
          await accountBox.put("userType", userType);

          if (userType == "manager_colis" || userType == 'admin') {
            // 🔥 accès direct
            Get.to(() => const ManageColis());
          } else if (userType == "driver") {
            try {
              final vehicleExists = await hasVehicule(token);

              if (vehicleExists) {
                // ✅ le livreur A un véhicule
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Page12()),
                );
              } else {
                // ❌ pas de véhicule → onboarding
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InfosVehicule(token: token, userId: userId),
                  ),
                );
              }
            } catch (e) {
              // En cas d'erreur API, on peut afficher un message ou log
              print("Erreur récupération profil : $e");
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Impossible de récupérer le profil")),
              );
            }
          }
        }

        if (state is LogingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {

        return Scaffold(
          body: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Container(
                    height: size.height * 0.24,
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xff1E2E3D),
                          Color(0xff152534),
                          Color(0xff0C1C2E),
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DD TAXI',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(
                          height: 6,
                        ),
                        Text(
                          'Connectez-vous à votre compte',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppTextFormField(
                          prefixIcon: Icon(Icons.phone),
                          labelText: 'Téléphone',
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          onChanged: (value) {
                            _formKey.currentState?.validate();
                          },
                          validator: (value) {
                            return value!.isEmpty
                                ? 'Veuillez entrer votre numero de téléphone'
                                : AppConstants.numRegex.hasMatch(value)
                                ? null
                                : 'Numéro de téléphone invalide';
                          },
                          controller: phoneController,
                        ),

                        AppTextFormField(
                          prefixIcon: Icon(Icons.password),
                          labelText: 'Mot de passe',
                          keyboardType: TextInputType.visiblePassword,
                          textInputAction: TextInputAction.done,
                          onChanged: (value) {
                            _formKey.currentState?.validate();
                            setState(() {});
                          },
                          validator: (value) {
                            return value!.isEmpty
                                ? 'Veuillez entrer un mot de passe'
                                : AppConstants.passwordRegex.hasMatch(value)
                                ? null
                                : 'Min 8 charactéres avec un ou des chiffres';
                          },
                          controller: passwordController,
                          obscureText: isObscure,
                          suffixIcon: Padding(
                            padding: const EdgeInsets.only(right: 15),
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  isObscure = !isObscure;
                                });
                              },
                              style: ButtonStyle(
                                minimumSize: MaterialStateProperty.all(
                                  const Size(48, 48),
                                ),
                              ),
                              icon: Icon(
                                isObscure
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                        if (state is LogingError)
                          Text(
                            state.message,
                            style: TextStyle(
                                color: Theme.of(context).primaryColor),
                          ),
                        TextButton(
                          onPressed: () {},
                          style: Theme.of(context).textButtonTheme.style,
                          child: Text(
                            'Mot de passe oublié ?',
                            style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 15,
                        ),
                        FilledButton(
                            onPressed:
                            _formKey.currentState?.validate() ?? false
                                ? () {
                              _login();
                            }
                                : null,
                            style: const ButtonStyle().copyWith(
                              backgroundColor: MaterialStateProperty.all(
                                _formKey.currentState?.validate() ?? false
                                    ? null
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: state is AuthLoading
                                ? const CircularProgressIndicator(
                                color: Colors.blue)
                                : Text(
                              'Connexion',
                              style: TextStyle(
                                color:
                                _formKey.currentState?.validate() ??
                                    false
                                    ? Colors.blue
                                    : Colors.black,
                              ),
                            )),
                        const SizedBox(
                          height: 30,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: Colors.grey.shade200,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Text(
                                'Ou connectez-vous avec',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: Colors.black),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: Colors.grey.shade200,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 30,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {},
                                style:
                                Theme.of(context).outlinedButtonTheme.style,
                                icon: SvgPicture.asset(
                                  Vectors.googleIcon,
                                  width: 14,
                                ),
                                label: const Text(
                                  'Google',
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 20,
                            ),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {},
                                style:
                                Theme.of(context).outlinedButtonTheme.style,
                                icon: SvgPicture.asset(
                                  Vectors.facebookIcon,
                                  width: 14,
                                ),
                                label: const Text(
                                  'Facebook',
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 25),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Vous n'avez pas de compte ?",
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.black),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                // builder: (_) => RegisterPage()
                              builder: (_) => BlocProvider<AuthCubit>(
                                create: (_) => AuthCubit(),
                                child: const RegisterPage(),
                              ),
                            ),
                          ),
                          style: Theme.of(context).textButtonTheme.style,
                          child: Text(
                            'Inscription',
                            style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      ),
    );

    //Methods
  }

  _login() async {

    // 1️⃣ Vider l'ancien token et info
    final loginBox = await Hive.openBox("login_data");
    final accountBox = await Hive.openBox("account_data");
    await loginBox.clear();
    await accountBox.clear();

    LoginRequest loginRequest = LoginRequest(
        phone: phoneController.text, password: passwordController.text);
    var cubit = context.read<AuthCubit>();
    cubit.login(loginRequest);
  }
}