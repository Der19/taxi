import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import '../Http_Request/http_request.dart';
import '../Models/Dto/UserDtoLogin.dart';
import '../Models/user.dart';
import '../Shared_Configs/shared_config.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static Future<http.Response?> login(UserDtoLogin u) async {
    final Box boxLogin = Hive.box("login");
    final Box boxAccount = Hive.box("account_data");

    try {
      var result = await HttpAuthRequest.loginUser(u);

      if (result == null) {
        Logger().e("Login failed: Null response from server");
        return http.Response("Server Error", 500);
      }

      Logger().d("Login Response Status Code: ${result.statusCode}");

      if (result.statusCode == 200) {
        var responseJson = jsonDecode(utf8.decode(result.bodyBytes));
        Logger().d("Response data: $responseJson");

        var user = responseJson['user'];
        var token = responseJson['token'];
        var accounts = responseJson['accounts'];

        if (user == null || token == null) {
          Logger().e("Invalid response structure: 'user' or 'token' is missing");
          return http.Response("Invalid server response", 500);
        }

        // Save token
        await _saveToHive(boxAccount, "token", token, "Token");

        // Save email
        await _saveToHive(boxAccount, "email", user['email'], "Email");

        // Save first and last name
        await _saveToHive(boxAccount, "first_name", user['first_name'], "First Name");
        await _saveToHive(boxAccount, "last_name", user['last_name'], "Last Name");

        // Save account number and balance
        if (accounts != null && accounts.isNotEmpty) {
          var account = accounts[0];
          await _saveToHive(boxAccount, "account_number", account['account_number'], "Account Number");
          await _saveToHive(boxAccount, "balance", account['balance'], "Balance");
        } else {
          Logger().e("Accounts data is empty or null.");
        }

        // Update login status
        await _saveToHive(boxLogin, "loginStatus", true, "Login Status");

        // Validate saved data
        _validateSavedData(boxAccount);

        return result;
      } else {
        Logger().e("Login failed with Status Code: ${result.statusCode}");
        print("📩 Response body: ${result.body}");

        return result;
      }
    } catch (e) {
      Logger().e("Error in login: $e");
      return http.Response('Error occurred during login', 500);
    }
  }

  static Future<void> _saveToHive(Box box, String key, dynamic value, String label) async {
    try {
      if (value != null && value.toString().isNotEmpty) {
        await box.put(key, value);
        Logger().i("$label saved to Hive: $value");
      } else {
        Logger().e("$label is missing or invalid.");
      }
    } catch (e) {
      Logger().e("Error saving $label to Hive: $e");
    }
  }

// new pour recuperer la balance
  static Future<Map<String, dynamic>?> fetchUnifiedAccount() async {
    try {
      final Box boxAccount = Hive.box("account_data");
      final String? token = boxAccount.get("token");

      if (token == null || token.isEmpty) {
        Logger().e("Token is missing or empty!");
        return null;
      }

      String endpoint = "${SharedConfig.BASE_URL}/unified-account/";
      Logger().i("Requesting unified account data from: $endpoint");

      final response = await http.get(
        Uri.parse(endpoint),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        Logger().i("Unified account data retrieved successfully.");
        return jsonDecode(response.body); // Return parsed JSON data
      } else {
        Logger().e("Failed to fetch unified account data: ${response.body}");
        return null;
      }
    } catch (e) {
      Logger().e("Error fetching unified account data: $e");
      return null;
    }
  }

// Validation method for saved data
  static void _validateSavedData(Box boxAccount) {
    final Box boxAccount0 = Hive.box("account_data");
    final email = boxAccount0.get("email");
    final accountNumber = boxAccount0.get("account_number");
    final token = boxAccount0.get("token");

    if (email == null || email.isEmpty) {
      Logger().e("Validation failed: Email is missing in Hive.");
    } else {
      Logger().i("Validation passed: Email is present in Hive.");
    }

    if (accountNumber == null || accountNumber.isEmpty) {
      Logger().e("Validation failed: Account number is missing in Hive.");
    } else {
      Logger().i("Validation passed: Account number is present in Hive.");
    }

    if (token == null || token.isEmpty) {
      Logger().e("Validation failed: Token is missing in Hive.");
    } else {
      Logger().i("Validation passed: Token is present in Hive.");
    }
  }

  static Future<void> _saveFirebaseToken() async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null && fcmToken.isNotEmpty) {
        final box = Hive.box("fmc_token");
        await box.put("device_token", fcmToken);
        Logger().i("✅ Firebase Device Token Stored: $fcmToken");
      } else {
        Logger().e("❌ Firebase token is null or empty.");
      }

      // 🔄 Écoute les changements de token
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        await Hive.box("fmc_token").put("device_token", newToken);
        Logger().i("🔄 Firebase Token Updated: $newToken");
      });

    } catch (e, stackTrace) {
      Logger().e("🔥 Error fetching Firebase token", error: e, stackTrace: stackTrace);
    }
  }


  static Future<http.Response> register(User u) async {
    try {
      var result = await HttpAuthRequest.registerUser(u);
      Logger().d("Register Response Status Code: ${result.statusCode}");
      return result;
    } catch (e) {
      Logger().e("Error in register: $e");
      return http.Response('Error', 500);
    }
  }

  static Future<http.Response> activateAccount(String code) async {
    try {
      var result = await HttpAuthRequest.activeAccount(code);
      Logger().d("Account Activation Response Status Code: ${result.statusCode}");
      return result;
    } catch (e) {
      Logger().e("Error in account activation: $e");
      return http.Response('Error', 500);
    }
  }

  static Future<http.Response> sendResetEmail(String email) async {
    try {
      var result = await HttpAuthRequest.sendEmailForForgetPassword(email);
      Logger().d("Password Reset Email Response Status Code: ${result.statusCode}");
      return result;
    } catch (e) {
      Logger().e("Error in sending reset email: $e");
      return http.Response('Error', 500);
    }
  }

  static Future<http.Response> resetPassword(String code, String password) async {
    try {
      var result = await HttpAuthRequest.resetPassword(code, password);
      Logger().d("Password Reset Response Status Code: ${result.statusCode}");
      return result;
    } catch (e) {
      Logger().e("Error in resetting password: $e");
      return http.Response('Error', 500);
    }
  }

  static Future<http.Response> logOut() async {
    final Box boxLogin = Hive.box("login");

    try {
      var result = await HttpAuthRequest.logOut();

      if (result.statusCode == 200) {
        Logger().d("Logout successful. Status Code: ${result.statusCode}");

        // Clear Hive data on logout
        boxLogin.delete("token");
        boxLogin.delete("email");
        boxLogin.delete("loginStatus");
        Hive.box("account_data").clear();
      } else {
        Logger().e("Logout failed with Status Code: ${result.statusCode}");
      }

      return result;
    } catch (e) {
      Logger().e("Error in logout: $e");
      return http.Response('Error', 500);
    }
  }

  // static Future<http.Response> logOut() async {
  //   final Box boxLogin = Hive.box("login");
  //
  //   try {
  //     var result = await HttpAuthRequest.logOut();
  //
  //     // ✅ Supprime uniquement les clés utiles
  //     await boxLogin.delete("token");
  //     await boxLogin.delete("email");
  //     await boxLogin.delete("loginStatus");
  //
  //     await Hive.box("account_data").clear();
  //
  //     Logger().d("✅ Déconnexion locale effectuée avec succès.");
  //     return result;
  //   } catch (e) {
  //     Logger().e("Erreur pendant la déconnexion: $e");
  //
  //     // Même en cas d’erreur, on supprime les clés sensibles
  //     await boxLogin.delete("token");
  //     await boxLogin.delete("email");
  //     await boxLogin.delete("loginStatus");
  //
  //     return http.Response('Error', 500);
  //   }
  // }


}
