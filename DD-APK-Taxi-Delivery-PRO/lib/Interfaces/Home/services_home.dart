// import 'dart:convert';
// import 'package:ddtransfer_test/Interfaces/Auth/login_chat.dart';
// import 'package:ddtransfer_test/Interfaces/Auth/login_transfert.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/ecommerce_home.dart';
// import 'package:ddtransfer_test/Services/Notifications/notifications.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
// import 'package:flutter_native_contact_picker/model/contact.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:hive/hive.dart';
// import 'package:logger/logger.dart';
//
// import '../../../Components/button.dart';
// import '../../../Constants/Theme.dart';
// import '../../../Services/Navigators/navigator.dart';
// import '../../../Services/OtherServices.dart';
// import '../../../Services/Popups/popups.dart';
// import '../Transfer/transfer_home.dart';
// import '../Auth/login.dart';
// import '../Auth/login_commerce.dart';
// import '../Transfer/Operations/mobile_scanner.dart';
// import '../Chat/Inscription/inscription.dart';
//
//
// class ServicesHome extends StatefulWidget {
//   const ServicesHome({super.key});
//
//   @override
//   State<ServicesHome> createState() => _ServicesHomeState();
// }
//
// class _ServicesHomeState extends State<ServicesHome>{
//
//   // final GlobalKey<FormState> _formKey = GlobalKey();
//   // bool isLoading = false;
//   // late final Box boxAccount;
//
//   Future<bool> isAuthenticated() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString('authToken') != null;
//   }
//
//   Widget build(BuildContext context) {
//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         // title: const Text('Achat de crédit'),
//         centerTitle: true,
//
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             // Logo à gauche
//             // ClipRRect(
//             //   borderRadius: BorderRadius.circular(20),
//             //   child: Image.asset(
//             //     'assets/imgs/logo.png',
//             //     height: 30,
//             //     width: 30, // Optionnel, pour un carré
//             //     fit: BoxFit.cover, // Pour bien remplir la zone
//             //   ),
//             // ),
//
//             // Titre centré (en réalité, ce sera visuellement centré par équilibrage)
//             const Expanded(
//               child: Center(
//                 child: Padding(
//                   padding: const EdgeInsets.only(left: 2.0), // ajuste selon l'effet
//                   child: Text(
//                     'Services',
//                     style: TextStyle(
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//
//             // Icônes à droite
//             Row(
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.login, color: Colors.white),
//                   onPressed: () {
//                     // Action de la notification
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => const Login(),
//                       ),
//                     );
//                   },
//                 ),
//                 // IconButton(
//                 //   icon: const Icon(Icons.more_vert, color: Colors.white),
//                 //   onPressed: () {
//                 //     // Action du menu
//                 //   },
//                 // ),
//               ],
//             ),
//           ],
//         ),
//       ),
//
//
//       backgroundColor: const Color(0xff323232),
//       body: Center(
//         child: GridView.count(
//           shrinkWrap: true,
//           crossAxisCount: 2,
//           crossAxisSpacing: 20,
//           mainAxisSpacing: 20,
//           padding: const EdgeInsets.all(20),
//           children: [
//             ServiceCard(
//               title: 'Diiman',
//               imagePath: 'assets/imgs/logo3.png',
//               gradient: LinearGradient(
//                 colors: [Color(0xFFe8b453), Color(0xFF1e1e1e)],
//                 // begin: Alignment.topLeft,
//                 // end: Alignment.bottomRight,
//                 begin: Alignment(-0.6, -0.4),
//                 end: Alignment(1.2, 1.0), // Coin bas droit
//                 stops: [0.0, 0.85],
//               ),
//               // onTap: () => Navigators.navigateToRoute(context, TransferOperation()),
//               // onTap: () {
//               //   Navigator.push(
//               //     context,
//               //     MaterialPageRoute(builder: (context) => ()),
//               //   );
//               // },
//             ),
//             ServiceCard(
//               title: 'DD\nE-commerce',
//               imagePath: 'assets/imgs/logo3.png',
//               gradient: LinearGradient(
//                 colors: [Color(0xFFe84949), Color(0xFF1e1e1e)],
//                 begin: Alignment(-0.6, -0.4),
//                 end: Alignment(1.2, 1.0), // Coin bas droit
//                 stops: [0.0, 0.85],
//               ),
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => EcommerceHome()),
//                 );
//               },
//             ),
//             ServiceCard(
//               title: 'DD Transfert',
//               imagePath: 'assets/imgs/logo3.png',
//               gradient: LinearGradient(
//                 colors: [Color(0xFF064b2f), Color(0xFF1e1e1e)],
//                 begin: Alignment(-0.6, -0.4),
//                 end: Alignment(1.2, 1.0), // Coin bas droit
//                 stops: [0.0, 0.85],
//               ),
//                 onTap: () async {
//                   bool loggedIn = await isAuthenticated();
//                   if (!loggedIn) {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => Login(
//                           onLoginSuccess: () {
//                             Navigator.pushReplacement(
//                               context,
//                               MaterialPageRoute(builder: (context) => const TransferHome()),
//                             );
//                           },
//                         ),
//                       ),
//                     );
//                   } else {
//                     // Si déjà connecté, aller directement à TransferHome
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (context) => const TransferHome()),
//                     );
//                   }
//                 }
//             ),
//
//
//             // ServiceCard(
//             //   title: 'DD Chat',
//             //   imagePath: 'assets/imgs/logo3.png',
//             //   gradient: LinearGradient(
//             //     colors: [Color(0xff49a0cc), Color(0xFF1e1e1e)],
//             //     begin: Alignment(-0.6, -0.4),
//             //     end: Alignment(1.2, 1.0), // Coin bas droit
//             //     stops: [0.0, 0.85],
//             //   ),
//             //   onTap: () {
//             //     Navigator.push(
//             //       context,
//             //       MaterialPageRoute(builder: (context) => LoginChat()),
//             //     );
//             //   },
//             // ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class ServiceCard extends StatelessWidget {
//   final String title;
//   final String imagePath;
//   final Gradient gradient;
//   final VoidCallback? onTap;
//
//   const ServiceCard({
//     super.key,
//     required this.title,
//     required this.imagePath,
//     required this.gradient,
//     this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector( // 👈 Rend le container cliquable
//       onTap: onTap,
//       child: Container(
//         decoration: BoxDecoration(
//           gradient: gradient,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.2),
//               blurRadius: 6,
//               offset: const Offset(2, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Image.asset(
//               imagePath,
//               width: 40,
//               height: 40,
//               fit: BoxFit.contain,
//             ),
//             const SizedBox(height: 10),
//             Text(
//               title,
//               textAlign: TextAlign.center,
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontSize: 18,
//                 fontWeight: FontWeight.w700,
//                 fontFamily: 'Segoe UI'
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
