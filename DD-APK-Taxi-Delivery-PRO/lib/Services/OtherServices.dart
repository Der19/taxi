import 'dart:convert';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../Http_Request/http_request.dart';
import '../Shared_Configs/shared_config.dart';

class OtherService {
  static Future<double> fetchBalance(String? token) async {
    try {
      if (token == null || token.isEmpty) {
        Logger().e('Token is null or empty!');
        return 0.0; // Retourne un solde par défaut si le token est manquant
      }

      var response = await HttpOthersRequest.getBalance(token);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data.containsKey('balance')) {
          // Convertir la chaîne en double en vérifiant son type
          return double.tryParse(data['balance'].toString()) ?? 0.0;
        } else {
          Logger().e('Response does not contain a valid balance: ${response.body}');
          return 0.0;
        }
      } else {
        Logger().e('Failed to fetch balance. Status Code: ${response.statusCode}, Body: ${response.body}');
        return 0.0;
      }
    } catch (e) {
      Logger().e('Error fetching balance: $e');
      return 0.0; // Retourne un solde par défaut en cas d'erreur
    }
  }

  static Future<Map<String, dynamic>?> getAccountDetails() async {
    try {
      final Box boxAccount = Hive.box("account_data");
      final String? accountNumber = boxAccount.get("account_number");
      final String? token = boxAccount.get("token");

      if (token == null || token.isEmpty) {
        throw Exception("Token is missing or empty.");
      }

      if (accountNumber == null || accountNumber.isEmpty) {
        throw Exception("Account number is missing or empty.");
      }

      String endpoint = "ddbank/accounts/$accountNumber/";
      String url = SharedConfig.BASE_URL + endpoint;

      Logger().i("Requesting account details from: $url");

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Token $token',
        },
      );

      if (response.statusCode == 200) {
        Logger().i("Account details retrieved successfully.");
        return jsonDecode(response.body); // Return parsed JSON as a Map
      } else {
        Logger().e("Error fetching account details: ${response.body}");
        return null; // Return null for error cases
      }
    } catch (e) {
      Logger().e("Exception in getAccountDetails: $e");
      return null;
    }
  }

  static TransferMoney(receiver, amount) async {
    try {
      var result = await HttpOthersRequest.transferMoney(receiver, amount);
      return result;
    } catch (e) {
      print(e.toString());
    }
  }
  static TransfertMoney({
    required String transactionType,
    required String sender,
    required String senderNumber,
    required String receiver,
    required String receiverNumber,
    required double amount,
  }) async {
    try {
      var result = await HttpOthersRequest.transfertMoney(
        receiver: receiver,
        receiverNumber: receiverNumber,
        amount: amount,
        transactionType: transactionType,
        sender: sender,
        senderNumber: senderNumber,
      );
      return result;
    } catch (e) {
      Logger().e("Error during interoperable transfer: $e");
      return null;
    }
  }


  static sendDeviceToken(String token, String accountNumber) async {
    if (token.isEmpty || accountNumber.isEmpty) {
      Logger().e("Token or Account number is missing");
      return null;
    }

    try {
      var result = await HttpOthersRequest.fmc_token(token, accountNumber);
      return result;
    } catch (e) {
      Logger().e(e);
      return null;
    }
  }

}
