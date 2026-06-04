import 'package:flutter/material.dart';

class HelpPage extends StatefulWidget {
  @override
  _HelpPageState createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  final TextEditingController _messageController = TextEditingController();

  void _sendFeedback() {
    final message = _messageController.text.trim();
    if (message.isNotEmpty) {
      // Simule l'envoi du message (ex: API, enregistrement local...)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Merci pour votre retour !")),
      );
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFef7ff),
      appBar: AppBar(
        title: Text("Aide et Commentaires",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.transparent ,
        iconTheme: IconThemeData(color: Colors.black),
      ),

      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              "Questions fréquentes",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            ExpansionTile(
              title: Text("Comment utiliser cette application ?"),
              children: [
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text("Accédez aux menus via la barre inférieure, puis suivez les instructions."),
                ),
              ],
            ),
            ExpansionTile(
              title: Text("Comment signaler un bug ?"),
              children: [
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text("Utilisez le formulaire ci-dessous pour nous envoyer un message."),
                ),
              ],
            ),
            SizedBox(height: 30),
            Text(
              "Envoyer un commentaire ou un problème",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _messageController,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: "Décrivez votre problème ou suggestion...",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _sendFeedback,
              icon: Icon(Icons.send),
              label: Text("Envoyer"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                padding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
