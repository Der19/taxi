// import 'package:dd_taxi/pages/Auth/login_page.dart';
// import 'package:dd_taxi/pages/Home/home_pro.dart';
// import 'package:dd_taxi/utils/navigators.dart';
// import 'package:dd_taxi/utils/popup.dart';
// import 'package:dd_taxi/utils/snack_bar.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/TaxiClient/HomeMap.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/TaxiClient/popup.dart';
import 'dart:convert';
import 'package:ddtransfer_test/Interfaces/Pages/Page3.dart';
import 'package:ddtransfer_test/Interfaces/Pages/Page41.dart';
import 'package:ddtransfer_test/Interfaces/Pages/infos_vehicule.dart';
import 'package:ddtransfer_test/Interfaces/Pages/login_page.dart';
import 'package:ddtransfer_test/Services/AuthService_client.dart';
import 'package:ddtransfer_test/widgets/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:dd_taxi/models/user.dart';
import 'package:ddtransfer_test/Services/AuthService.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:meta/meta.dart';
import 'package:logger/logger.dart';
import 'package:http/http.dart' as http;

import '../../../../../Models/user_pro.dart';
import '../../../../../Services/AuthService.dart';
import '../../../../../Services/Navigators/navigator.dart';
// import '../../../TaxiClient/Auth/login_page.dart';
// import '../../Home/Profile/profile.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  String? authToken;

  AuthCubit() : super(AuthInitial());
  //On utilises Auth Services
  final AuthServiceClient _authService = AuthServiceClient();

  //Pour se connecter
  login(LoginRequest loginRequest) async {
    emit(AuthLoading());

    // Appel du service pour récupérer le login
    LoginResult result = await _authService.login(loginRequest);
    LoginResponse? userData = result.loginResponse;
    String errorMessage = "";

    // Vérifier si la requête a réussi
    if (result.statusCode == 200 && userData != null) {
      // Récupérer le userType, ou chaîne vide si null
      final userType = userData.user.userType ?? "";

      // Autoriser uniquement certains types d'utilisateur (ex: pas "driver")

      // if (userType != "driver") {
      if (userType == "driver" || userType == "client" || userType == "manager_colis") {
        // ✅ Sauvegarde des données dans Hive
        var loginDataBox = Hive.box("login_data");
        loginDataBox.put("isLogged", true);
        loginDataBox.put("phone", userData.user.phone);
        loginDataBox.put("password", loginRequest.password);
        loginDataBox.put("token", userData.token);

        var accountDataBox = Hive.box("account_data");
        accountDataBox.put("id", userData.user.id);
        accountDataBox.put("email", userData.user.email ?? "");
        accountDataBox.put("adresse", userData.user.adresse ?? "");
        accountDataBox.put("firstName", userData.user.firstName ?? "");
        accountDataBox.put("lastName", userData.user.lastName ?? "");
        accountDataBox.put("userType", userType);
        accountDataBox.put("isAppLaunchedTheFirstTime", true);
        accountDataBox.put("phone", userData.user.phone);
        accountDataBox.put("expiry", userData.expiry);

        // Réinitialiser le token madjindo seulement si session active non cochée
        final madjindoBox = await Hive.openBox("madjindo_data");
        final sessionActive = madjindoBox.get("madjindo_session_active") == true;
        if (!sessionActive) {
          await madjindoBox.delete("madjindo_token");
        }

        emit(LoginSucess(loginResponse: result.loginResponse));

        // Auto-login silencieux sur madjindo-api avec les mêmes credentials
        final email = userData.user.email ?? "";
        if (email.isNotEmpty) {
          _tryMadjindoAutoLogin(email, loginRequest.password);
        }

      } else {
        // ❌ Utilisateur non autorisé
        emit(LogingError(message: "Vous n'êtes pas autorisé à utiliser cette application"));
      }
    } else {
      // Gestion des erreurs côté serveur
      if (result.body != null) {
        if (result.body!.containsKey("non_field_errors")) {
          errorMessage = result.body!["non_field_errors"][0];
        } else {
          errorMessage = "Une erreur s'est produite, veuillez réessayer";
        }
      } else {
        errorMessage = "Une erreur s'est produite, veuillez réessayer";
      }

      emit(LogingError(message: errorMessage));
    }
  }


//Pour se déconnecter
//   logOut(BuildContext context) async {
//     //On emmet le state AuthLoading et on affiche un popup de déconexion
//     emit(AuthLoading());
//     CustomPopup.showPopup(context, "Déconnexion...");
//     int response = await AuthServiceClient.logOut();
//     if (response == 1) {
//       emit(AuthLoggedOut());
//       Navigators.navigateToRouteReplacement(context, const LoginPage());
//     } else {
//       CustomPopup.dismissPopup(context);
//
//       CustomPopup(
//           context, "Erreur lors de la déconnexion. Veuillez réesayer.",
//           durationInSeconds: 4);
//       emit(LogOutError(
//           message: "Erreur lors de la déconnexion. Veuillez réesayer."));
//       Logger().e(response);
//     }
//   }

//Pour s'inscrire
  Future<int> register(
      RegistrationRequest registrationRequest,
      BuildContext context,
      ) async {
    emit(AuthLoading());

    final RegistrationResult registrationResult =
    await _authService.register(registrationRequest);

    if (registrationResult.statusCode == 201 &&
        registrationResult.registrationResponse != null) {

      final registrationResponse =
      registrationResult.registrationResponse!;

      emit(RegisteringSucess(
        registrationResponse: registrationResponse,
      ));

      // 🔥 Récupération de l'ID utilisateur
      // final int userId = RegistrationResponse.id;

      // Connexion automatique après inscription
      // await login(
      //   LoginRequest(
      //     phone: registrationRequest.phone,
      //     password: registrationRequest.password,
      //   ),
      // );
      return registrationResponse.id;
    }

    // ----- GESTION DES ERREURS -----
    String errorMessage = "Une erreur s'est produite, veuillez réessayer";

    Logger().e(registrationResult.statusCode);
    Logger().e(registrationResult.body);

    if (registrationResult.body != null) {
      if (registrationResult.body!.containsKey('phone')) {
        errorMessage = "Numéro de téléphone déjà utilisé.";
      } else if (registrationResult.body!.containsKey('email')) {
        errorMessage = "Adresse email invalide ou déjà utilisée.";
      }
    }

    CustomSnackBar.showError(context, errorMessage);
    emit(RegisterError(message: errorMessage));

    // 🔥 Obligatoire pour respecter Future<int>
    throw Exception(errorMessage);
  }


  Future<void> _tryMadjindoAutoLogin(String email, String password) async {
    const madjindoBase = "http://127.0.0.1:8080/madjindo-api";
    try {
      final loginResp = await http.post(
        Uri.parse("$madjindoBase/api/login"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'login': email, 'password': password}),
      );
      if (loginResp.statusCode != 200) return;

      final token = jsonDecode(loginResp.body)['id_token'];

      final userResp = await http.get(
        Uri.parse("$madjindoBase/api/utilisateur-connecte"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (userResp.statusCode != 200) return;

      final user = jsonDecode(userResp.body);
      final profils = (user['profilUtilisateurs'] as List? ?? []);
      final isChauffeur = profils.any((p) {
        final nom = (p['profil']?['nom'] ?? '').toString().toLowerCase();
        return nom.contains('chauffeur');
      });

      if (isChauffeur) {
        final box = await Hive.openBox("madjindo_data");
        await box.put("madjindo_token", token);
        Logger().i("Madjindo auto-login OK pour $email");
      }
    } catch (_) {
      // Silencieux — l'user peut se connecter manuellement si besoin
    }
  }

//Pour naviger vers Home une fois la connexion effectuée
  void navigateToHomePage(BuildContext context) {
    emit(NavigationInProgress());
    Navigators.navigateToRouteReplacement(context, Page3());
  }
}
