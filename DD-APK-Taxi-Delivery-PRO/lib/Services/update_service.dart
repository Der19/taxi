// import 'package:dd_taxi/http_request/auth_http_request.dart';
// import 'package:dd_taxi/http_request/update_http_request.dart';
// import 'package:dd_taxi/models/user.dart';
import 'dart:convert';

import 'package:ddtransfer_test/Models/user_pro.dart';
// import 'package:get/get_connect/http/src/response/response.dart' as http;
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

class UpdateService {
  final UpdateHttpRequest _updateHttpRequest = UpdateHttpRequest();

  Future<BasicResponse> updateUserDetails(UpdateUserDetails updateUserDetails) async {
    // Enregistrer les données mises à jour dans Hive
    updateUserDataOnHive(){
      var _accountDataBox = Hive.box("account_data");
      _accountDataBox.put("firstName", updateUserDetails.firstName);
      _accountDataBox.put("lastName", updateUserDetails.lastName);
      _accountDataBox.put("phone", updateUserDetails.phone);
      _accountDataBox.put("email", updateUserDetails.email);
      _accountDataBox.put("adresse", updateUserDetails.adresse);
    }

    BasicResponse basicResponse = await _updateHttpRequest.updateUserData(updateUserDetails);
    if(basicResponse.statusCode==200){
      updateUserDataOnHive();
    }

    return basicResponse;
  }

  Future<BasicResponse> updatePassword(UpdatePassword updatePassword) async {
    //recuperer l'id de l'utilisateur
    String id = Hive.box("account_data").get("id").toString();
    updatePassword.id=id;
    Logger().e(id);
    // Enregistrer les données mises à jour dans Hive
    updateUserDataOnHive(){
      var _loginDataBox = Hive.box("login_data");
      _loginDataBox.put("password", updatePassword.password);
    }
    BasicResponse basicResponse =  await _updateHttpRequest.updatePassword(updatePassword);

    if(basicResponse.statusCode==200){
      updateUserDataOnHive();
    }
    return basicResponse;
  }

}



class UpdateHttpRequest {
  final String baseUrl;

  UpdateHttpRequest({this.baseUrl = "http://192.168.1.44:8000/"});

  Future<BasicResponse> updateUserData(UpdateUserDetails details) async {
    final response = await put(
      "users/update", // endpoint correspondant à ton API
      details.toJson(),
    );

    return BasicResponse(
      statusCode: response.statusCode,
      body: jsonDecode(response.body),
    );
  }

  Future<http.Response> put(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse("$baseUrl/$endpoint");

    final response = await http.put(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    return response;
  }


  Future<BasicResponse> updatePassword(UpdatePassword updatePassword) async {
    final response = await put(
      "users/update-password/${updatePassword.id}",
      updatePassword.toJson(),
    );

    return BasicResponse(
      statusCode: response.statusCode,
      body: jsonDecode(response.body),
    );
  }
}