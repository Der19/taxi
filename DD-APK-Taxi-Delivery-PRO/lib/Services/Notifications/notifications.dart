
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';


class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Box boxAccount = Hive.box("account_data");

    // On récupère la liste de notifications depuis Hive
    final List notifications = boxAccount.get("notifications", defaultValue: []);

    return Scaffold(
      backgroundColor: Color(0xFFFef7ff),
      appBar: AppBar(
        title: Text("Notifications",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: notifications.isEmpty
          ? const Center(
        child: Text(
          "Aucune notification",
          style: TextStyle(fontSize: 16),
        ),
        )
          : ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          final bool isRead = notification['isRead'] == true;

          return ListTile(
            title: Text(
              notification['title'],
              style: TextStyle(
                fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
              ),
            ),
            subtitle: Text(notification['body']),
            trailing: isRead
                ? null
                : Icon(Icons.circle, color: Colors.red, size: 10),
            onTap: () {
              // Marquer comme lue et sauvegarder
              notification['isRead'] = true;

              // Sauvegarde la modification dans Hive
              notifications[index] = notification;
              boxAccount.put("notifications", notifications);

              // Rafraîchir la page
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => NotificationsPage()),
              );
            },
          );
        },
      ),
    );
  }
}
