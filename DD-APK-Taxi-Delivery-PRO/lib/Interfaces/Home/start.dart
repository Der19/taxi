import 'dart:async';
import 'dart:convert';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/ecommerce_home.dart';
// import 'package:ddtransfer_test/Interfaces/Transfer/Operations/depot.dart';
// import 'package:ddtransfer_test/Interfaces/Transfer/transfer_home.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page3.dart';
import 'package:ddtransfer_test/Interfaces/Pages/login_page.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../Constants/Theme.dart';
import '../../Models/Dto/UserDtoLogin.dart';
import '../../Services/AuthService.dart';
import '../../Services/Navigators/navigator.dart';
import '../Auth/login.dart';
import '../Onboard/onboard.dart';
import '../main_layout.dart';

import '../../Interfaces/Home/services_home.dart';


class Start extends StatefulWidget {
  const Start({super.key});

  @override
  _StartState createState() => _StartState();
}

class _StartState extends State<Start> {

  Timer? _timer;

  final Box _boxLogin = Hive.box("login");
  var isLogin = false;
  var isLoginFailed = false;
  var isAnyError = false;

  @override
  void initState() {
    super.initState();
    if (_boxLogin.get("loginStatus") ?? false) {
      _attemptLogin();
    }
    _timer = Timer(Duration(seconds:2), _redirectToHome);
  }

  @override
  void dispose() {
    _timer?.cancel(); // Important : annuler le timer pour éviter les fuites mémoire
    super.dispose();
  }

  void _redirectToHome() {
    Navigators.navigateToRouteReplacement(context, LoginPage());
  }

  Future<void> _attemptLogin() async {
    setState(() {
      isLogin = true;
      isLoginFailed = false;
    });

    final email = _boxLogin.get("email", defaultValue: "");
    final password = _boxLogin.get("password", defaultValue: "");

    if (email.isEmpty || password.isEmpty) {
      _handleLoginFailure("Missing credentials.");
      return;
    }

    final userDtoLogin = UserDtoLogin(email: email, password: password);
    final response = await AuthService.login(userDtoLogin);

    if (response == null) {
      _handleLoginFailure("Server unavailable. Please try again later.");
      return;
    }

    if (response.statusCode == 200) {
      _handleLoginSuccess(response);
    } else {
      _handleLoginFailure(response.body ?? "Login failed with code ${response.statusCode}.");
    }
  }

  void _handleLoginSuccess(http.Response response) {
    setState(() {
      isLogin = false;
    });

    final responseJson = jsonDecode(response.body);
    _boxLogin.put("token", responseJson['token']);

    if (responseJson["user"]["userType"] == "client") {
      Navigators.navigateToRoute(context, MainLayout());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Vous n'êtes pas autorisé à utiliser cette application.")),
      );
      // Navigators.navigateToRouteReplacement(context, EcommerceHome());

    }
  }

  void _handleLoginFailure(String message) {
    setState(() {
      isLogin = false;
      isLoginFailed = true;
      isAnyError = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }


  @override
  Widget build(BuildContext context) {
    final isAppLaunchedTheFirstTime =
    Hive.box("account_data").get("isAppLaunchedTheFirstTime", defaultValue: false);

    // return isAppLaunchedTheFirstTime
    //     ? ConcentricAnimationOnboarding()
    //     : GestureDetector(
    //   onTap: isLogin
    //       ? null
    //       : () {
    //     if (isLoginFailed) {
    //       _attemptLogin();
    //     } else {
    //       Navigator.push(
    //         context,
    //         MaterialPageRoute(builder: (context) =>Page3()),
    //       );
    //     }
    //   },
      return Scaffold(
        // backgroundColor: ArgonColors.sombrelIght,
        // backgroundColor: const Color(0xff323232),
        // body: Center(
        body: Container(

          decoration: const BoxDecoration(
            // gradient: LinearGradient(
            //   begin: Alignment(0.0, 0.0),
            //   end: Alignment(2.0, 3.80),
            //   colors: [Color(0xffed3b49), Color(0xfffefafa)],
            //   stops: [0.0, 1.0],
            // ),
            gradient: LinearGradient(
              begin: Alignment(0.0, 0.0),
              end: Alignment(0.0, 16.80),
              colors: [
                Color(0xffed3b49), // rouge
                Color(0xfffefafa), // blanc
              ],
              stops: [0.0, 0.1], // le blanc commence à 10% du gradient
            ),
          ),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 70),
              ClipRRect(
                borderRadius: BorderRadius.circular(50.0),
                child: Image.asset(
                  "assets/imgs/logo.png",
                  width: 120.0,
                  height: 120.0,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 10),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     Text(
              //       "DD",
              //       style: TextStyle(
              //         fontFamily: 'Segoe UI',
              //         fontSize: 49,
              //         color: const Color(0xff49cc90),
              //         fontWeight: FontWeight.w700,
              //         letterSpacing: 2.0,
              //       ),
              //     ),
              //     Text(
              //       " PAY",
              //       style: TextStyle(
              //         fontFamily: 'Segoe UI',
              //         fontSize: 49,
              //         color: const Color(0xffffffff),
              //         fontWeight: FontWeight.w700,
              //         letterSpacing: 2.0,
              //       ),
              //     ),
              //   ],
              // ),
              const SizedBox(height: 60),
              Center(
                child: isLogin
                    ? CircularProgressIndicator(
                  // color: Theme.of(context).primaryColor,
                  color: Colors.red,

                  // backgroundColor: Theme.of(context).primaryColorLight,
                )
                    : Text(
                  isLoginFailed ? "Réessayer" : "",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 60),
              if (isAnyError)
                Text(
                  "Votre compte est ou a été désactivée",
                  style: TextStyle(color: Theme.of(context).primaryColorLight),
                ),
            ],
          ),
        ),
    );
  }
}
