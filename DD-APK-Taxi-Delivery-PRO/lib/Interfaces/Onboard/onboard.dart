// import 'package:concentric_transition/concentric_transition.dart';
// import 'package:flutter/material.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:get/get.dart';
// import 'package:hive_flutter/hive_flutter.dart';
//
// import '../Auth/login.dart';
//
// final pages = [
//   const PageData(
//     icon: FontAwesomeIcons.wallet,
//     title: "Profitez d'une portefeuille intégré !",
//     bgColor: Color(0xff3b1791),
//     textColor: Colors.white,
//   ),
//   const PageData(
//     icon: FontAwesomeIcons.moneyBillTrendUp,
//     title: "Payez, transférez ou  déposez votre argent , comme vous le voulez ! ",
//     bgColor: Color(0xfffab800),
//     textColor: Color(0xff3b1790),
//   ),
//   const PageData(
//     icon: FontAwesomeIcons.moneyBillTransfer,
//     title: "Profitez de notre interoperabilité , envoyez votre argent entre pluiseurs portefeuille !",
//     bgColor: Color(0xffffffff),
//     textColor: Color(0xff3b1790),
//   ),
// ];
//
// class ConcentricAnimationOnboarding extends StatelessWidget {
//   const ConcentricAnimationOnboarding({super.key});
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     //L'application a déja été ouvert au moins une fois.
//
//     Hive.box("account_data").put("isAppLaucchedTheFirstTime", true);
//
//     final screenWidth = MediaQuery.of(context).size.width;
//     return Scaffold(
//       body: ConcentricPageView(
//         colors: pages.map((p) => p.bgColor).toList(),
//         radius: screenWidth * 0.1,
//         nextButtonBuilder: (context) => Padding(
//           padding: const EdgeInsets.only(left: 3), // visual center
//           child: Icon(
//             Icons.navigate_next,
//             size: screenWidth * 0.08,
//           ),
//         ),
//         // enable itemcount to disable infinite scroll
//         itemCount: pages.length,
//         scaleFactor: 2,
//           onFinish:(){Get.to(Login());},
//         itemBuilder: (index) {
//           final page = pages[index % pages.length];
//           return SafeArea(
//             child: _Page(page: page),
//           );
//         },
//       ),
//     );
//   }
// }
//
// class PageData {
//   final String? title;
//   final IconData? icon;
//   final Color bgColor;
//   final Color textColor;
//
//   const PageData({
//     this.title,
//     this.icon,
//     this.bgColor = Colors.white,
//     this.textColor = Colors.black,
//   });
// }
//
// class _Page extends StatelessWidget {
//   final PageData page;
//
//   const _Page({required this.page});
//
//
//   @override
//   Widget build(BuildContext context) {
//     final screenHeight = MediaQuery.of(context).size.height;
//
//
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(
//           padding: const EdgeInsets.all(18.0),
//           margin: const EdgeInsets.all(18.0),
//           decoration:
//           BoxDecoration(shape: BoxShape.circle, color: page.textColor),
//           child: Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Icon(
//               page.icon,
//               size: screenHeight * 0.1,
//               color: page.bgColor,
//             ),
//           ),
//         ),
//         Text(
//           page.title ?? "",
//           style: TextStyle(
//               color: page.textColor,
//               fontSize: screenHeight * 0.025,
//               fontWeight: FontWeight.w400),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }
// }
