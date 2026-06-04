import 'dart:convert';
// import 'package:dd_taxi/models/user.dart';
// import 'package:dd_taxi/constants/app_constants.dart';
import 'package:ddtransfer_test/Models/vehicule_request.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../Constants/app_constants.dart';
import '../Models/driver_profile_request.dart';
import '../Models/user_pro.dart';

class AuthHttpRequest {
  final String baseUrl = AppConstants.serverUrl1;

  Future<LoginResult> login(LoginRequest loginRequest) async {
    try {
      final url = Uri.parse('$baseUrl/ddbank/login/');
      final Map<String, String> headers = {'Content-Type': 'application/json'};
      final Map<String, dynamic> body = {
        'phone_number': loginRequest.phone,
        'password': loginRequest.password,
      };

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );
      Logger().e(response.body);
      if (response.statusCode == 200) {
        LoginResponse loginResponse =
        LoginResponse.fromJson(jsonDecode(response.body));

        return LoginResult(
            statusCode: response.statusCode, loginResponse: loginResponse);
      } else {
        Logger().e('Failed to login: ${response.statusCode}');
        
        // Only try to parse JSON if response body is not empty
        dynamic responseBody;
        try {
          if (response.body.isNotEmpty) {
            responseBody = json.decode(response.body);
          }
        } catch (e) {
          Logger().e('Error parsing response body: $e');
        }

        return LoginResult(
            statusCode: response.statusCode, body: responseBody);
      }
    } catch (error) {
      Logger().e('Error during login: $error');
      return LoginResult(statusCode: -1); // Set a custom code for error
    }
  }

  static getHeaderWithToken() {
    Box _boxLogin = Hive.box("login_data");

    print('          ----------------------------------    ${_boxLogin.get("token")}');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Token ${_boxLogin.get("token")}',
    };
  }

  Future<RegistrationResult> register(
      RegistrationRequest registrationRequest) async {
    Logger().e(registrationRequest.adresse);
    try {
      final url = Uri.parse('$baseUrl/ddbank/create-user/');
      final Map<String, String> headers = {'Content-Type': 'application/json'};
      final Map<String, dynamic> body = {
        'email': registrationRequest.email,
        'password': registrationRequest.password,
        'phone_number': registrationRequest.phone,
        'first_name': registrationRequest.firstName,
        'last_name': registrationRequest.lastName,
        'user_type': registrationRequest.userType,
        'adresse': registrationRequest.adresse,
      };

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 201) {
        RegistrationResponse registrationResponse =
        RegistrationResponse.fromJson(jsonDecode(response.body));

        return RegistrationResult(
            statusCode: response.statusCode,
            registrationResponse: registrationResponse);
      } else {
        Logger().e('Failed to register: ${response.statusCode}');

        return RegistrationResult(
            statusCode: response.statusCode, body: json.decode(response.body));
      }
    } catch (error) {
      Logger().e('Error during registering: $error');
      return RegistrationResult(statusCode: -1);
    }
  }

  Future<int> logOut() async {
    try {
      final url = Uri.parse('$baseUrl/auth/logout/');
      final response = await http.post(url, headers: getHeaderWithToken());
      if (response.statusCode != 204) {
        return -1;
      } else {
        return 1;
      }
    } catch (error) {
      // Handle network or other errors
      Logger().e('Error: $error');
      return -1;
    }
  } 



  // static Future<BasicResponse> createDriverProfileApi(DriverProfileRequest request) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse("${AppConstants.serverUrl1}/driver/profile/"),
  //       headers: getHeaderWithToken(),
  //       body: jsonEncode(request.toJson()),
  //     );
  //
  //     final body = response.body.isNotEmpty ? jsonDecode(response.body) : {};
  //
  //     return BasicResponse(
  //       statusCode: response.statusCode,
  //       body: body,
  //     );
  //   } catch (e) {
  //     return BasicResponse(
  //       statusCode: 500,
  //       body: {"error": e.toString()},
  //     );
  //   }
  // }

  static Future<BasicResponse> createDriverProfileApi(
      DriverProfileRequest request, {
        VehiculeRequest? vehicule,
      }) async {
    final data = request.toJson();
    if (vehicule != null) {
      data["vehicule"] = vehicule.toJson();
    }


    final payload = {
      "numeroPermis": request.numeroPermis,
      "dateEmissionPermis": request.dateEmissionPermis,
      "assurance": request.assurance,
      if (vehicule != null)
        "vehicule": {
          "typeVehicule": vehicule.typeVehicule,
          "marque": vehicule.marque,
          "modele": vehicule.modele,
          "annee": vehicule.annee,
          "nombrePlaces": vehicule.nombrePlaces,
          "matricule": vehicule.matricule,
          "couleur": vehicule.couleur,
        }
    };

    print("📦 PAYLOAD ENVOYÉ → ${jsonEncode(payload)}");

    final response = await http.put(
      Uri.parse("${AppConstants.deliveryUrl}/driver/profile/"),
      headers: getHeaderWithToken(),
      body: jsonEncode(data),
    );

    print("📥 STATUS CODE → ${response.statusCode}");
    print("📥 RESPONSE BODY → ${response.body}");

    print('................, $response');

    return BasicResponse(
      statusCode: response.statusCode,
      body: jsonDecode(response.body),
    );
  }


  static Future<BasicResponse> createVehiculeApi(VehiculeRequest request) async {
    try {
      final response = await http.post(
        Uri.parse("${AppConstants.deliveryUrl}/vehicule/"),
        headers: getHeaderWithToken(),
        body: jsonEncode(request.toJson()),
      );

      final body = response.body.isNotEmpty ? jsonDecode(response.body) : {};

      return BasicResponse(
        statusCode: response.statusCode,
        body: body,
      );
    } catch (e) {
      return BasicResponse(
        statusCode: 500,
        body: {"error": e.toString()},
      );
    }
  }




}
