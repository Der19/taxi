import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

class Navigators {
  static final Logger _logger = Logger();

  static void navigateToRoute(BuildContext context, Widget destination) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => destination),
    ).catchError((e) {
      _logger.e("Error during navigation: $e");
    });
  }

  static void navigateToRouteReplacement(BuildContext context, Widget destination) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => destination),
    ).catchError((e) {
      _logger.e("Error during navigation: $e");
    });
  }
}
