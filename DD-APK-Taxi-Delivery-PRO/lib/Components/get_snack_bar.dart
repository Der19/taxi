

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Constants/Theme.dart';

class GetSnack {
  static showGetSnackMinimized(VoidCallback? onPressed) {
    Get.snackbar(
      '',
      '',
      backgroundColor: Colors.red[400]!,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP
      ,
      icon: Icon(
        Icons.location_off,
        color: Colors.white,
      ),
      borderRadius: 20, // Adjust the radius as needed
      isDismissible: true,
      margin: EdgeInsets.only(
          top: 10, left: Get.width - 120, right: 5), // Adjust the left margin
      duration: Duration(days: 1),
      padding: EdgeInsets.all(10), // Adjust padding to control size
      mainButton: TextButton(
        onPressed: onPressed,
        child: Icon(
          Icons.arrow_forward_ios,
          color: Colors.white,
        ),
      ),
    );
  }

  static void showGetSnack(String title, String message, Duration duration,
      {Color? backgroundColor,
      Color textColor = Colors.white,
      Icon? icon,
        bool onTop=true,
      VoidCallback? onPressed}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: backgroundColor ?? Colors.red[400],
      colorText: textColor,
      shouldIconPulse: true,
      barBlur: 20.0,
      duration: duration,
      isDismissible: true,
      snackPosition: onTop==true? SnackPosition.TOP : SnackPosition.BOTTOM,
      icon: icon,
      mainButton: TextButton(
        onPressed: onPressed,
        child: Icon(
          Icons.arrow_forward_ios,
          color: textColor,
        ),
      ),
      margin: EdgeInsets.only(top: 3),
      padding: EdgeInsets.all(10),
      borderRadius: 10,
      snackStyle: SnackStyle.FLOATING,
    );
  }

//Snackbar en cas de sucess ou de erreur
  static void showMessageGetSnack(String title, String message, Duration duration,
      {Color? backgroundColor,
        Color textColor = Colors.white,
        Icon? icon,
        bool onTop=true,
        VoidCallback? onPressed}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: backgroundColor ?? ArgonColors.darkBlue,
      colorText: textColor,
      shouldIconPulse: true,
      duration: duration,
      isDismissible: true,
      snackPosition: onTop==true? SnackPosition.TOP : SnackPosition.BOTTOM,
      mainButton: TextButton(
        onPressed: onPressed,
        child: icon ?? SizedBox.shrink()
      ),
      padding: EdgeInsets.all(10),
      snackStyle: SnackStyle.GROUNDED,
    );
  }


  static void showGetRawSnack(String title, String message, Duration duration, bool callbackIcon,
      {Color? backgroundColor,

      Color textColor = Colors.white,
      Icon? icon,
      VoidCallback? onPressed}) {
    Get.rawSnackbar(
      messageText: Text(message,style: TextStyle(color: textColor),),
      backgroundColor: backgroundColor?? Colors.red[400]!,
      shouldIconPulse: true,
      barBlur: 20.0,
      duration: duration,
      isDismissible: true,
      snackPosition: SnackPosition.TOP,
      icon: icon,
      mainButton: callbackIcon ? TextButton(
        onPressed: onPressed,
        child: Icon(
          Icons.arrow_forward_ios,
          color: textColor,
        ),
      ):SizedBox.shrink(),
      borderRadius: 10,
        margin: EdgeInsets.zero,
        snackStyle: SnackStyle.GROUNDED,    );
  }

}
