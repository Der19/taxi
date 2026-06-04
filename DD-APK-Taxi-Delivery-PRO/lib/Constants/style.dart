import 'package:flutter/material.dart';

TextStyle textStyleNormal = const TextStyle(
  color: Color(0XFF000000),
  fontSize: 14.0,
  fontWeight: FontWeight.normal,
  // //               fontFamily: 'Segoe UI',

  fontFamily: 'Segoe UI',
);

TextStyle textStyleImportant = TextStyle(
  color: Colors.black,
  fontSize: 16.0,
  fontWeight: FontWeight.w600,
  // fontFamily: "OpenSans",
  fontFamily: 'Segoe UI',

);

TextStyle textStyleWhite = const TextStyle(
  color: Color(0XFFFFFFFF),
  fontSize: 14.0,
  fontWeight: FontWeight.normal,
  fontFamily: 'Segoe UI',
  // fontFamily: "OpenSans",
);

TextStyle textBoldBlack = const TextStyle(
  color: Color(0XFF000000),
  fontSize: 14.0,
  fontWeight: FontWeight.bold,
  fontFamily: 'Segoe UI',
  // fontFamily: "OpenSans",
);

TextStyle textBoldWhite = const TextStyle(
  color: Color(0XFFFFFFFF),
  fontSize: 10.0,
  fontWeight: FontWeight.bold,
  fontFamily: 'Segoe UI',
  // fontFamily: "OpenSans",
);

TextStyle textBlackItalic = const TextStyle(
  color: Color(0XFF000000),
  fontSize: 14.0,
  fontWeight: FontWeight.normal,
  fontStyle: FontStyle.italic,
  fontFamily: 'Segoe UI',
  // fontFamily: "OpenSans",
);

TextStyle textGrey = const TextStyle(
  color: Colors.grey,
  fontSize: 14.0,
  fontWeight: FontWeight.normal,
  fontFamily: 'Segoe UI',
  // fontFamily: "OpenSans",
);

TextStyle textGreyBold = const TextStyle(
  color: Colors.grey,
  fontSize: 14.0,
  fontWeight: FontWeight.bold,
  fontFamily: 'Segoe UI',


);

TextStyle textStyleBlue = const TextStyle(
  color: primaryColor,
  fontSize: 14.0,
  fontWeight: FontWeight.normal,
  fontFamily: 'Segoe UI',


);

TextStyle textStyleActive = const TextStyle(
  color: Color(0xFFF44336),
  fontSize: 14.0,
  fontWeight: FontWeight.normal,
  fontFamily: 'Segoe UI',


);

TextStyle textStyleValidate = const TextStyle(
  color: Color(0xFFF44336),
  fontSize: 11.0,
  fontWeight: FontWeight.normal,
  fontStyle: FontStyle.italic,
  fontFamily: 'Segoe UI',


);

TextTheme _buildTextTheme(TextTheme base) {
  return base.copyWith(
      // subtitle1: base.subtitle1.copyWith(
      //   fontFamily: 'GoogleSans',
      // ),
      );
}

TextStyle textGreen = const TextStyle(
  color: Color(0xFF00c497),
  fontSize: 14.0,
  fontWeight: FontWeight.normal,
  fontFamily: 'Segoe UI',


);

final ThemeData base = ThemeData.light();

ThemeData appTheme = ThemeData(
  primaryColor: primaryColor,
  indicatorColor: Colors.white,
  splashColor: Colors.white24,
  splashFactory: InkRipple.splashFactory,
  canvasColor: Colors.white,
  scaffoldBackgroundColor: Colors.white,
  cardColor: const Color(0xFFB00020),
  iconTheme: IconThemeData(color: primaryColor),
  buttonTheme: const ButtonThemeData(
    textTheme: ButtonTextTheme.primary,
  ),
  textTheme: _buildTextTheme(base.textTheme),
  primaryTextTheme: _buildTextTheme(base.primaryTextTheme),
  colorScheme: const ColorScheme(
    brightness: Brightness.light, // Définir la luminosité comme "light"
    primary: primaryColor,
    onPrimary: Colors.black,
    secondary: secondary,
    onSecondary: Colors.white,
    error: Colors.red,
    onError: Colors.white,
    surface: Colors.white,
    onSurface: Colors.black,
  ),
);


///todo
Color textFieldColor = const Color.fromRGBO(168, 160, 149, 0.6);
const Color whiteColor = Color(0XFFFFFFFF);
const Color blackColor = Color(0XFF242A37);
const Color disabledColor = Color(0XFFF7F8F9);
const Color greyColor = Colors.grey;
Color greyColor2 = Colors.grey.withOpacity(0.3);
const Color activeColor = Color(0xFFF44336);
const Color redColor = Color(0xFFFF0000);
const Color buttonStop = Color(0xFFF44336);
const Color primaryColor = Color(0xFFFFD428);
const Color secondary = Color(0xFFFF8900);
const Color facebook = Color(0xFF4267b2);
const Color googlePlus = Color(0xFFdb4437);
const Color yellow = Colors.pinkAccent;
const Color green1 = Colors.lightGreen;
const Color green2 = Colors.green;
const Color blueColor = Color(0xFF1152FD);

const Color greenColor = Color(0xFF00c497);
//const Color greyColor = Colors.grey;

TextStyle textStyleSmall = const TextStyle(
    color: Color.fromRGBO(255, 255, 255, 0.8),
    fontSize: 12.0,
    fontFamily: "Roboto",
    fontWeight: FontWeight.bold);

//Image miniLogo = Image(
//    image: ExactAssetImage("assets/header-logo.png"),
//    height: 28.0,
//    width: 20.0,
//    alignment: FractionalOffset.center);

TextStyle headingWhite = TextStyle(
  color: Colors.black,
  fontSize: 22.0,
  fontWeight: FontWeight.bold,
  fontFamily: 'Segoe UI',
);

TextStyle headingWhite18 = TextStyle(
  color: Colors.white,
  fontSize: 18.0,
  fontWeight: FontWeight.normal,
  fontFamily: 'Segoe UI',
);

TextStyle headingRed = TextStyle(
  color: redColor,
  fontSize: 22.0,
  fontWeight: FontWeight.normal,
  fontFamily: 'Segoe UI',
);

TextStyle headingGrey = TextStyle(
  color: Colors.grey,
  fontSize: 22.0,
  fontWeight: FontWeight.normal,
  fontFamily: 'Segoe UI',
);

TextStyle heading18 = TextStyle(
  color: Colors.white,
  fontSize: 14.0,
  fontWeight: FontWeight.normal,
  fontFamily: 'Segoe UI',
);

TextStyle heading18Black = TextStyle(
  color: blackColor,
  fontSize: 18.0,
  fontWeight: FontWeight.bold,
  fontFamily: 'Segoe UI',


);

TextStyle headingBlack = TextStyle(
  color: blackColor,
  fontSize: 22.0,
  fontWeight: FontWeight.bold,
  fontFamily: 'Segoe UI',


);

TextStyle headingPrimaryColor = TextStyle(
  color: primaryColor,
  fontSize: 22.0,
  fontWeight: FontWeight.bold,
  fontFamily: 'Segoe UI',
);

TextStyle headingLogo = TextStyle(
  color: blackColor,
  fontSize: 22.0,
  fontWeight: FontWeight.bold,
  fontFamily: 'Segoe UI',


);

TextStyle heading35 = TextStyle(
  color: Colors.white,
  fontSize: 35.0,
  fontWeight: FontWeight.bold,
  fontFamily: 'Segoe UI',
);

TextStyle heading35Black = TextStyle(
  color: blackColor,
  fontSize: 35.0,
  fontWeight: FontWeight.bold,
  fontFamily: 'Segoe UI',
);

const Color transparentColor = Color.fromRGBO(0, 0, 0, 0.2);
const Color activeButtonColor = Color.fromRGBO(43, 194, 137, 50.0);
const Color dangerButtonColor = Color(0XFFf53a4d);

int getColorHexFromStr(String colorStr) {
  colorStr = "FF$colorStr";
  colorStr = colorStr.replaceAll("#", "");
  int val = 0;
  int len = colorStr.length;
  for (int i = 0; i < len; i++) {
    int hexDigit = colorStr.codeUnitAt(i);
    if (hexDigit >= 48 && hexDigit <= 57) {
      val += (hexDigit - 48) * (1 << (4 * (len - 1 - i)));
    } else if (hexDigit >= 65 && hexDigit <= 70) {
      // A..F
      val += (hexDigit - 55) * (1 << (4 * (len - 1 - i)));
    } else if (hexDigit >= 97 && hexDigit <= 102) {
      // a..f
      val += (hexDigit - 87) * (1 << (4 * (len - 1 - i)));
    } else {
      throw FormatException("An error occurred when converting a color");
    }
  }
  return val;
}
