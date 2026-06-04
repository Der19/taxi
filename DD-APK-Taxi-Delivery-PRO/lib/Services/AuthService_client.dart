// import 'package:dd_taxi/http_request/auth_http_request.dart';
// import 'package:dd_taxi/models/user.dart';
import 'package:ddtransfer_test/Services/auth_http_request.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:logger/logger.dart';

import '../Models/user_pro.dart';

class AuthServiceClient {
  final AuthHttpRequest _authHttpRequest = AuthHttpRequest();

  Future<LoginResult> login(LoginRequest loginRequest) async {
    return await _authHttpRequest.login(loginRequest);
  }

  Future<RegistrationResult> register(
      RegistrationRequest registrationRequest) async {
    Logger().e(registrationRequest.email);
    return await _authHttpRequest.register(registrationRequest);
  }

  logOut() async {
    try {
      var result = await _authHttpRequest.logOut();
      if (result == 1) {
        final Box boxLogin = Hive.box("login_data");
        boxLogin.clear();

        return 1;
      } else {
        return -1;
      }
    } catch (e) {
      Logger().e(e);
      return -1;
    }
  }
}
