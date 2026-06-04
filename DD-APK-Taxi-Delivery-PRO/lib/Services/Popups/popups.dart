import 'dart:async';
import 'package:flutter/material.dart';

import '../../Components/button.dart';
import '../../Constants/Theme.dart';

class Popup {
  static Future<bool?> showConfirmDialog(BuildContext context, String text) {
    Completer<bool?> completer = Completer<bool?>();

    Widget cancelButton = CustomButton(
      text: "Annuler",
      onPressed: () {
        Navigator.pop(context); // Close the dialog
        completer.complete(false);
      },
    );
    Widget confirmedButton = CustomButton(
      text: "Confirmer",
      onPressed: () {
        Navigator.pop(context); // Close the dialog
        completer.complete(true);
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: Text("Confirmation"),
      content: Text(text),
      actions: [
        cancelButton,
        SizedBox(height: 10),
        confirmedButton,
      ],
    );
    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
    return completer.future;
  }

  static Future<void> showMyDialog(String text, BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: SizedBox(
            height: 100,
            child: Center(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  text,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: 20),
                CircularProgressIndicator(
                  color: ArgonColors.sombre,
                ),
              ],
            )),
          ),
        );
      },
    );
  }
}
