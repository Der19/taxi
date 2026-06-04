// models/contact.dart
class Contact {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String avatar;

  Contact({
    required this.id,
    required this.firstName,
    required this.email,
    required this.lastName,
    required this.phone,
    this.avatar = 'assets/imgs/avatar.jpg',
  });

  String get fullName => '$firstName $lastName';

  // Méthodes pour convertir vers/ depuis Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'avatar': avatar,
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      email: map['email'],
      phone: map['phone'],
      avatar: map['avatar'] ?? 'assets/avatar.png',
    );
  }
}