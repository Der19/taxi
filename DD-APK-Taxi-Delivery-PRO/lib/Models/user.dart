class User {
  int? id;
  String first_name;
  String last_name;
  String gender;
  String? email;
  String password;
  String password2;
  String phone_number;
  String userType;

  User({
    this.id,
    this.userType="client",
    required this.first_name,
    required this.last_name,
    required this.gender,
    this.email,
    required this.password,
    required this.password2,
    required this.phone_number,
  });

  // 🔥 Ajout du constructeur fromJson
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      first_name: json['first_name'].toString(),
      last_name: json['last_name'].toString(),
      email: json['email'].toString(),
      gender: json['gender'].toString(),
      password: json['password'].toString(),
      password2: json['password2'].toString(),
      phone_number: json['phone_number'].toString(), // attention au champ exact du backend
      userType: json['userType'].toString(),
    );
  }

  Map<String, dynamic> toBody() {
    return {
      "first_name": first_name,
      "last_name": last_name,
      "gender": gender,
      "email": email,
      "password": password,
      "password2": password2,
      "phone_number": phone_number,
      "userType": userType,
    };
  }
}