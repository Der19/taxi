import 'package:flutter/material.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_native_contact_picker/model/contact.dart';

class ContactSelector extends StatefulWidget {
  const ContactSelector({super.key});

  @override
  _ContactSelectorState createState() => _ContactSelectorState();
}

class _ContactSelectorState extends State<ContactSelector> {
  final FlutterNativeContactPicker _contactPicker = FlutterNativeContactPicker();
  Contact? _contact;

  Future<void> _selectContact() async {
    try {
      final Contact? contact = await _contactPicker.selectContact();
      setState(() {
        _contact = contact;
      });
    } catch (e) {
      print("Erreur de sélection de contact : \$e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sélecteur de Contact")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _contact != null && _contact!.fullName != null
                  ? _contact!.fullName!
                  : "Aucun contact sélectionné",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: _selectContact,
              child: const Text(
                "Sélectionner un contact",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
