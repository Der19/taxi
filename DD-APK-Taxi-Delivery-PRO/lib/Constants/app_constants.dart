import 'package:flutter/material.dart';


class AppConstants {
  AppConstants._();

  static final navigationKey = GlobalKey<NavigatorState>();

  static final RegExp emailRegex = RegExp(
    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.([a-zA-Z]{2,})+",
  );

  static final RegExp numRegex = RegExp(r'^(76|77|78|75|70)\d{7}$');

  static final RegExp passwordRegex = RegExp(
    r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$',
  );

  // Money regex with minimum value of 5
  static final int moneyMin = 5;

  static const String serverUrl = "SharedConfig.BASE_URL";
  static const String serverUrl1 = "http://127.0.0.1:8000";
  static const String serverUrl2 = "http://127.0.0.1:8000";
  static const String deliveryUrl = "$serverUrl1/delivery";


  static const String webSocketServerUrl = "$serverUrl/ws/chat/public_room/";
  static const String googleMapsApiKey =
      "AIzaSyAnOx-qp9paoaJaqW2ipkHNt98_m_xXWps";
}