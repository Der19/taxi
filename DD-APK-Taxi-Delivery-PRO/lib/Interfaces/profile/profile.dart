// notifications.dart

// import 'package:flutter/material.dart';
//
// class ProfilePage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Profil")),
//       body: Center(child: Text("Ici s'affichent les infos du profil.")),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../Models/user.dart';
import '../../Shared_Configs/shared_config.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => ProfilePageState();
}

class ProfilePageState extends State<ProfilePage> {

  List<User> users = [];

  String? _recipientEmail;
  User? _currentUser;


  String capitalize(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) =>
    word.isNotEmpty
        ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
        : '')
        .join(' ');
  }

  void initstate() {
    super.initState();

    _fetchUsers();

}

  Future<void> _fetchUsers() async {
    try {
      final response = await http.get(Uri.parse("${SharedConfig.BASE_URL}ddecommerce/users/"));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          users = data.map<User>((json) => User.fromJson(json)).toList();
        });
      }
    } catch (e) {
      print("Erreur récupération utilisateurs: $e");
    }
  }
  @override
  Widget build(BuildContext context) {
    final Box boxAccount = Hive.box("account_data");

    // On récupère les données du compte
    final String firstName = boxAccount.get("first_name", defaultValue: "") ?? "";
    final String lastName = boxAccount.get("last_name", defaultValue: "") ?? "";
    final String email = boxAccount.get("email", defaultValue: "") ?? "";
    final String phoneNumber = boxAccount.get("phone_number", defaultValue: "") ?? "";

    if (email != null) {
      final currentUser =
      users.firstWhere((u) => u.email?.toLowerCase() == _recipientEmail!.toLowerCase(), orElse: () =>
          User(
            // id: 0, email: _recipientEmail!, firstName: "", lastName: "", phone: ""
            first_name: "",
            last_name: "",
            gender: "",
            password: "",
            password2: "",
            userType: "",
            phone_number: "",
            email: email,
          ));
      setState(() {
        _currentUser = currentUser;
      });
    }

    return Scaffold(
      backgroundColor: Color(0xfffef7ff),
      appBar: AppBar(
        title: Text("Profil",
           style: TextStyle(color: Colors.grey[850])
        ),
        centerTitle: true,
        // backgroundColor: Colors.grey[850],
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.grey[850]),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          children: [
            // Icône de profil
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey[100],
              child: Icon(
                Icons.person,
                size: 50,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 16),

            // Nom
            Text(
              // firstName,
              capitalize("$firstName $lastName"),
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 8),

            // Email
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.email, size: 18, color: Colors.grey[700]),
                SizedBox(width: 6),
                Text(email),
              ],
            ),

            SizedBox(height: 8),

            // Téléphone
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.phone, size: 18, color: Colors.grey[700]),
                SizedBox(width: 6),
                Text("${_currentUser?.phone_number}"),
              ],
            ),

            SizedBox(height: 24),

            // Bouton modifier
            ElevatedButton.icon(
              onPressed: () {
                // Naviguer vers une page de modification si besoin
              },
              icon: Icon(Icons.edit,color: Colors.grey[850],),
              label: Text("Modifier le profil",
                style: TextStyle(color: Colors.grey[850])
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[300],
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),

            SizedBox(height: 8),

            // Déconnexion
            ElevatedButton.icon(
              onPressed: () {
                // Logique de déconnexion (ex: vider Hive, retourner à login)
                Navigator.pop(context);
              },
              icon: Icon(Icons.logout,color: Colors.grey[850],),
              label: Text("Se déconnecter",
                style: TextStyle(color: Colors.grey[850] ),
                 ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[300],
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
