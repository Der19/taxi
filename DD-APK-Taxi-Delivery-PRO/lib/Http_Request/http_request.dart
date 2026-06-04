//F:\All_Projects\Projects_2024\DDBank_transfert_APK-23_24-main1\DDBank_transfert_APK-23_24-main\lib\Http_Request\http_request.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import '../Models/Dto/UserDtoLogin.dart';
import '../Models/transaction.dart';
import '../Models/user.dart';
import '../Shared_Configs/shared_config.dart';

class HttpAuthRequest {
  static Map<String, String> getHeaderWithTokenGiven(String token) {
    if (token.isEmpty) {
      throw Exception("Provided token is empty.");
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Token $token',
    };
  }

  static Future<http.Response?> loginUser(UserDtoLogin u) async {
    // String endpoint = "ddbank/login/";
    // String url = SharedConfig.BASE_URL + endpoint;
    final url = "${SharedConfig.BASE_URL}ddbank/login/";

    // try {
    //   return await http.post(
    //     Uri.parse(url),
    //     body: u.toBody(),
    //   );
    // } catch (e) {
    //   Logger().e("Login request failed: $e");
    //   return null;
    // }
    try {
      return await http.post(Uri.parse(url), body: u.toBody());
    } catch (e) {
      Logger().e("Login failed: $e");
      return null;
    }
  }

  static Future<http.Response> logOut({String token = ""}) async {
    // String endpoint = "ddbank/logout/";
    // String url = SharedConfig.BASE_URL + endpoint;
    //
    // try {
    //   return token.isEmpty
    //       ? await http.post(Uri.parse(url), headers: HttpUtils.getHeaderWithToken())
    //       : await http.post(Uri.parse(url), headers: getHeaderWithTokenGiven(token));
    // } catch (e) {
    //   Logger().e("Logout failed: $e");
    //   return http.Response("Server Error", 500);
    // }
    final url = "${SharedConfig.BASE_URL}ddbank/logout/";
    try {
      final headers = token.isEmpty
          ? HttpUtils.getHeaderWithToken()
          : getHeaderWithTokenGiven(token);
      return await http.post(Uri.parse(url), headers: headers);
    } catch (e) {
      Logger().e("Logout failed: $e");
      return http.Response("Server Error", 500);
    }
  }

  static Future<http.Response> registerUser(User u) async {
    // String endpoint = "ddbank/create-user/";
    // try {
    //   return await http.post(Uri.parse(SharedConfig.BASE_URL + endpoint), body: u.toBody());
    // } catch (e) {
    //   Logger().e("Registration failed: $e");
    //   return http.Response("Server Error", 500);
    // }
    final url = "${SharedConfig.BASE_URL}ddbank/create-user/";
    try {
      return await http.post(Uri.parse(url), body: u.toBody());
    } catch (e) {
      Logger().e("Registration failed: $e");
      return http.Response("Server Error", 500);
    }
  }

  static Future<http.Response> activeAccount(String code) async {
    // String endpoint = "api/active-account";
    // try {
    //   return await http.post(Uri.parse(SharedConfig.BASE_URL + endpoint), body: {"code": code});
    // } catch (e) {
    //   Logger().e("Account activation failed: $e");
    //   return http.Response("Server Error", 500);
    // }
    final url = "${SharedConfig.BASE_URL}api/active-account";
    try {
      return await http.post(Uri.parse(url), body: {"code": code});
    } catch (e) {
      Logger().e("Activation failed: $e");
      return http.Response("Server Error", 500);
    }
  }

  static Future<http.Response> sendEmailForForgetPassword(String email) async {
    // String endpoint = "api/reset-mail-sender";
    // try {
    //   return await http.post(Uri.parse(SharedConfig.BASE_URL + endpoint), body: {"email": email});
    // } catch (e) {
    //   Logger().e("Failed to send reset email: $e");
    //   return http.Response("Server Error", 500);
    // }
    final url = "${SharedConfig.BASE_URL}api/reset-mail-sender";
    try {
      return await http.post(Uri.parse(url), body: {"email": email});
    } catch (e) {
      Logger().e("Reset email failed: $e");
      return http.Response("Server Error", 500);
    }
  }

  static Future<http.Response> resetPassword(String code, String password) async {
    // String endpoint = "api/reset";
    // try {
    //   return await http.post(
    //     Uri.parse(SharedConfig.BASE_URL + endpoint),
    //     body: {"password": password, "code": code},
    //   );
    // } catch (e) {
    //   Logger().e("Password reset failed: $e");
    //   return http.Response("Server Error", 500);
    // }
    final url = "${SharedConfig.BASE_URL}api/reset";
    try {
      return await http.post(Uri.parse(url), body: {
        "password": password,
        "code": code,
      });
    } catch (e) {
      Logger().e("Password reset failed: $e");
      return http.Response("Server Error", 500);
    }
  }
}
class HttpOthersRequest {

  static String sanitizeAmount(dynamic amount) {
    return int.parse(double.parse(amount.toString()).toInt().toString()).toString();
  }

  /// Fetches the historical transaction data from the backend.
  ///
  /// [transactionType] - Optional filter for the type of transaction (e.g., transfer, payment).
  /// [dateStart] - Optional start date for filtering transactions (in ISO 8601 format).
  /// [dateEnd] - Optional end date for filtering transactions (in ISO 8601 format).
  ///
  /// Returns a `Future` containing a list of `Transaction` objects.
  static Future<List<Map<String, dynamic>>> getHistoriqueTransfer({
    String? transactionType,
    String? dateStart,
    String? dateEnd,
   }) async {
  final queryParams = {
  if (transactionType != null) 'transaction_type': transactionType,
  if (dateStart != null) 'date_start': dateStart,
  if (dateEnd != null) 'date_end': dateEnd,
  };

  final uri = Uri.parse("${SharedConfig.BASE_URL}ddbank/transaction-history/")
      .replace(queryParameters: queryParams);

  final response = await http.get(uri, headers: HttpUtils.getHeaderWithToken());

  if (response.statusCode == 401) throw Exception("Unauthorized");
  if (response.statusCode >= 200 && response.statusCode < 300) {
  return List<Map<String, dynamic>>.from(json.decode(response.body));
  } else {
  Logger().e("Error fetching transactions: ${response.body}");
  throw Exception("Error ${response.statusCode}");
  }
  }

  // }) async {
  //   try {
  //     // Build query parameters for filtering transactions based on user input
  //     final queryParams = {
  //       if (transactionType != null) 'transaction_type': transactionType, // Add transaction type if provided
  //       if (dateStart != null) 'date_start': dateStart, // Add start date if provided
  //       if (dateEnd != null) 'date_end': dateEnd, // Add end date if provided
  //     };
  //
  //     // Construct the API endpoint URL with query parameters
  //     final uri = Uri.parse("${SharedConfig.BASE_URL}ddbank/transaction-history/")
  //         .replace(queryParameters: queryParams);
  //
  //     // Send the GET request to the API with appropriate headers (including authentication)
  //     final response = await http.get(
  //       uri,
  //       headers: HttpUtils.getHeaderWithToken(),
  //     );
  //
  //     // Log the status and body of the response for debugging purposes
  //     Logger().i("Response Status: ${response.statusCode}");
  //     Logger().i("Response Body: ${response.body}");
  //     Logger().d("Response type: ${response.runtimeType}");
  //     Logger().d("Response content: $response");
  //
  //     // Handle the case where the token is expired or invalid
  //     if (response.statusCode == 401) {
  //       throw Exception("Unauthorized: Token expired or invalid.");
  //     }
  //
  //     // Handle successful responses (status codes in the 200-299 range)
  //     if (response.statusCode >= 200 && response.statusCode < 300) {
  //       // Decode the JSON response into a list of dynamic objects
  //       final List<dynamic> jsonData = json.decode(response.body);
  //
  //       // Map each JSON object into a `Transaction` object and return the list
  //       final transactions = jsonData.map((e) => Transaction.fromJson(e)).toList();
  //       Logger().i("Parsed Transactions: $transactions");
  //
  //       return List<Map<String, dynamic>>.from(json.decode(response.body));
  //     } else {
  //       // Log and throw an exception if the response indicates a server error or other issue
  //       Logger().e("Failed to fetch transactions: ${response.body}");
  //       throw Exception("Failed to fetch transaction history. Status Code: ${response.statusCode}");
  //     }
  //   } catch (e) {
  //     // Log and rethrow any exceptions encountered during the process
  //     Logger().e("Error fetching transaction history: $e");
  //     throw Exception("Error fetching transaction history: $e");
  //   }
  // }

  static Future<http.Response> transferMoney(String receiver, double amount, {bool isPayement = false}) async {
    // Use the correct endpoint
    String endpoint = "ddbank/transfer/";

    // Align payload structure
    // var body = {
    //   "receiver": receiver,       // Receiver's phone number
    //   "amount": amount.toString() // Amount as a string
    // };
    int amountInt = amount.toInt();
    var body = {
      "receiver": receiver,
      "amount": amountInt.toString(),
    };


    try {
      String url = SharedConfig.BASE_URL + endpoint;
      Logger().i("Sending transfer request to: $url with body: $body");

      final response = await http.post(
        Uri.parse(url),
        body: jsonEncode(body),  // Convert to JSON
        headers: HttpUtils.getHeaderWithToken(), // Add authentication headers
      );

      if (response.statusCode == 200) {
        Logger().i("Transfer successful: ${response.body}");
      } else {
        Logger().e("Transfer failed with status: ${response.statusCode}, body: ${response.body}");
      }

      return response;
    } catch (e) {
      Logger().e("Exception during transfer: $e");
      return http.Response("Server Error", 500);
    }
  }// transfer P2P



  // 🔁 Traitement d'une transaction (paiement ou autre)
  static Future<http.Response> processTransaction({
    required String sender,
    required String senderNumber,
    required String receiver,
    required String receiverNumber,
    required double amount,
    required String transactionType,
  }) async {
    final body = {
      "receiver": receiver,
      "receiverNumber": receiverNumber,
      "amount": sanitizeAmount(amount),
      "transactionType": transactionType,
      "envoyeur": sender,
      "numeroEnvoyeur": senderNumber,
    };

    // return await _postRequest(
    //   endpoint: 'transactions', // adapte selon ton endpoint
    //   body: body,
    //   transactionType: transactionType,
    // );
    return await http.post(
      Uri.parse("${SharedConfig.BASE_URL}transactions"),
      headers: HttpUtils.getHeaderWithToken(),
      body: jsonEncode(body),
    );
  }



  static Future<http.Response> transfertMoney({
    required String receiver,
    required String receiverNumber,
    required double amount,
    required String transactionType,
    required String sender,
    required String senderNumber,
  }) async {
    String endpoint = "ddbank/transfert/";
    int amountInt = amount.toInt();
    var body = {
      "receiver": receiver,
      "receiverNumber": receiverNumber,
      "amount": amountInt.toString(),
      "transactionType": transactionType,
      "envoyeur": sender,
      "numeroEnvoyeur": senderNumber,
    };


    try {
      String url = SharedConfig.BASE_URL + endpoint;
      Logger().i("Sending interoperable transfer request to: $url with body: $body");

      final response = await http.post(
        Uri.parse(url),
        body: jsonEncode(body),
        headers: HttpUtils.getHeaderWithToken(),
      );

      if (response.statusCode == 200) {
        Logger().i("Interoperable transfer successful: ${response.body}");
      } else {
        Logger().e(
            "Interoperable transfer failed with status: ${response.statusCode}, body: ${response.body}");
      }

      return response;
    } catch (e) {
      Logger().e("Exception during interoperable transfer: $e");
      return http.Response("Server Error", 500);
    }
  }

// transfer interoperability

  // static Future<http.Response> fmc_token(String token, String accountNumber) async {
  //   if (token.isEmpty || accountNumber.isEmpty) {
  //     Logger().e("Token or Account number is missing");
  //     return http.Response("Invalid Token or Account Number", 400);
  //   }
  //
  //   String endpoint = "ddbank/token/$accountNumber/";
  //
  //   var body = {
  //     "token": token,
  //   };
  //
  //   try {
  //     return await http.post(
  //       Uri.parse(SharedConfig.BASE_URL + endpoint), // Access BASE_URL correctly
  //       body: jsonEncode(body),
  //       headers: {
  //         "Content-Type": "application/json",
  //         "Authorization": "Bearer $token",
  //       },
  //     );
  //   } catch (e) {
  //     Logger().e("Token registration failed: $e");
  //     return http.Response("Server Error", 500);
  //   }
  // }
  static Future<http.Response> fmc_token(String token, String accountNumber) async {
    final url = "${SharedConfig.BASE_URL}ddbank/token/$accountNumber/";
    final body = {"token": token};
    return await http.post(Uri.parse(url),
        body: jsonEncode(body),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        });
  }

  static Future<http.Response> getBalance(String token) async {
    final url = "${SharedConfig.BASE_URL}ddbank/balance/";
    return await http.get(Uri.parse(url), headers: {
      'Authorization': 'Token $token',
      'Content-Type': 'application/json',
    });
  }

  static Future<String?> fetchQrCode(Box boxAccount) async {
    final userEmail = boxAccount.get("email");
    if (userEmail == null) return null;

    final url = "${SharedConfig.BASE_URL}ddbank/qrcode?email=$userEmail";

    final response = await http.get(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
    });

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return data['qr_code_url'];
    } else {
      Logger().e("QR Code fetch failed: ${response.body}");
      return null;
    }
  }
}

class HttpUtils {
  static Map<String, String> getHeaderWithToken() {
    final token = Hive.box("account_data").get("token");
    if (token == null || token.isEmpty) {
      throw Exception("Token requis.");
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Token $token',
    };
  }
}

class ApiService {
  static const Map<String, String> endpoints = {
    'om-to-wave': "interoperabilite/om-to-wave/",
    'om-to-free': "interoperabilite/om-to-free/",
    'om-to-ddbank': "interoperabilite/om-to-ddbank/",
    'wave-to-om': "interoperabilite/wave-to-om/",
    'wave-to-free': "interoperabilite/wave-to-free/",
    'wave-to-ddbank': "interoperabilite/wave-to-ddbank/",
    'free-to-om': "interoperabilite/free-to-om/",
    'free-to-wave': "interoperabilite/free-to-wave/",
    'free-to-ddbank': "interoperabilite/free-to-ddbank/",
    'ddbank-to-free': "interoperabilite/ddbank-to-free/",
    'ddbank-to-wave': "interoperabilite/ddbank-to-wave/",
    'ddbank-to-om': "interoperabilite/ddbank-to-om/",
  };

  static Future<http.Response> _postRequest({
    required String transactionType,
    required String endpoint,
    required String senderNumber,
    required String receiverNumber,
    required double amount,
  }) async {
    final token = Hive.box("account_data").get("token");
    if (token == null || token.isEmpty) {
      throw Exception("Token manquant. Veuillez vous connecter.");
    }

    final url = SharedConfig.BASE_URL + endpoint;
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Token $token',
    };

    int amountInt = amount.toInt(); // ← ajoute cette ligne si pas déjà là
    final body = {
      'sender_number': senderNumber,
      'receiver_number': receiverNumber,
      'amount': amountInt.toString(),
    };


    Logger().i("Appel API : $url");
    Logger().i("Headers : $headers");
    Logger().i("Body : $body");

    try {
      final response = await http.post(Uri.parse(url), headers: headers, body: jsonEncode(body));
      Logger().i("Réponse : ${response.statusCode} - ${response.body}");
      return response;
    } catch (e) {
      Logger().e("Erreur réseau : $e");
      throw Exception("Erreur réseau : $e");
    }
  }


  static Future<http.Response> initiateTransfer({
    required String transactionType,
    required String senderNumber,
    required String receiverNumber,
    required double amount,
  }) async {
    final endpoint = endpoints[transactionType];
    if (endpoint == null) {
      throw Exception("Transaction type invalide : $transactionType");
    }

    final url = SharedConfig.BASE_URL + endpoint;
    final headers = HttpUtils.getHeaderWithToken();
    final body = {
      'sender_number': senderNumber,
      'receiver_number': receiverNumber,
      'amount': HttpOthersRequest.sanitizeAmount(amount),
    };

    return await http.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );
  }
}








