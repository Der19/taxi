// Dart model for the login request
class LoginRequest {
  final String phone;
  final String password;

  LoginRequest({
    required this.phone,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'password': password,
    };
  }
}

// Dart models for the registration requests
class RegistrationRequest {
  final String ? email;
  final String ? adresse;
  final String password;
  final String password2;
  final String firstName;
  final String lastName;
  final String userType;
  final String phone;

  RegistrationRequest({
    required this.password,
    required this.password2,
    required this.firstName,
    required this.lastName,
    required this.userType,
    required this.phone,
    required this.email,
    required this.adresse
  });

  Map<String, dynamic> toJson() {
    return {
      'password': password,
      'password2': password2,
      'first_name': firstName,
      'last_name': lastName,
      'userType': userType,
      'phone': phone,
      'email': email,
      'adresse': adresse,
    };
  }
}

// Dart model pour les reponses aprés connexion
class LoginResponse {
  final String expiry;
  final String token;
  final User user;

  LoginResponse({
    this.expiry = '',
    required this.token,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      expiry: json['expiry'] ?? '',
      token: json['token'],
      user: User.fromJson(json['user']),
    );
  }
}





// Dart model pour les reponses aprés inscription
class RegistrationResponse {
  final int id;
  final String firstName;
  final String lastName;
  final String userType;
  final String phone;
  final String email;

  RegistrationResponse({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.userType,
    required this.phone,
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'userType': userType,
      'phone': phone,
    };
  }

  factory RegistrationResponse.fromJson(Map<String, dynamic> json) {
    return RegistrationResponse(
      id: json['id'] ?? 0,
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      userType: json['user_type'] ?? json['userType'] ?? '',
      phone: json['phone_number'] ?? json['phone'] ?? '',
      email: json['email'] ?? '',
    );
  }
}

// Dart model for the user details
class User {
  final int id;
  final String? email;
  final String? adresse;
  final String password;
  final String phone;
  final String? firstName;
  final String? lastName;
  final String? userType;

  User({
    required this.id,
    this.email,
    required this.password,
    required this.phone,
    this.firstName,
    this.lastName,
    this.userType,
    this.adresse
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      adresse: json['adresse'],
      email: json['email'],
      password: json['password'] ?? '',
      phone: json['phone_number'] ?? json['phone'] ?? '',
      firstName: json['first_name'],
      lastName: json['last_name'],
      userType: json['user_type'] ?? json['userType'],
    );
  }
}


//Model pour les reponses basique venant du serveur
class BasicResponse{
  final int statusCode;
  Map<String, dynamic>? body;
  BasicResponse({required this.statusCode,this.body});
}



// Dart model for update the user details
class UpdateUserDetails {
  final String? email;
  final String phone;
  final String? adresse;
  final String? firstName;
  final String? lastName;

  UpdateUserDetails({
    this.email,
    this.firstName,
    this.lastName,
    this.adresse,
    required this.phone
  });

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'adresse': adresse,
      'email': email,
      'phone': phone,
    };
  }
}





// Dart model for update the user details
class UpdatePassword {
  String ? id ;
  final String password;
  final String password2;
  final String oldPassword;

  UpdatePassword({
    required this.id,
    required this.password,
    required this.password2,
    required this.oldPassword,

  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'password': password,
      'password2': password2,
      'old_password': oldPassword,
    };
  }
}






//NB IL FAUT DIFFERENCTIER LES REPONSES APRES LOGIN ET APRES INSCRIPTION (LoginResponse et RegistrationResponse) et les resultats aprés LOGIN ET INSCRIPTION
//L'un  (LoginResponse et RegistrationResponse) contient  les données qui sont renvoyées par le serveur  et l'autre (LoginResult et RegistrationResult) le resultat de la requéte.
//Donc LoginResponse et RegistrationResponse sont incluent respectivement dans LoginResult et RegistrationResult en plus de la statusCode et du body (en cas d'eventuelle message d'erreur venant du serveur)

//Dart model pour le resultat de la requete  login avec le statusCode
class LoginResult {
  final int statusCode;
  Map<String, dynamic>? body;
  final LoginResponse? loginResponse;
  LoginResult({required this.statusCode, this.loginResponse, this.body});
}


//Dart model pour le resultat de la requete  register avec le statusCode
class RegistrationResult {
  final int statusCode;
  Map<String, dynamic>? body;
  final RegistrationResponse? registrationResponse;
  RegistrationResult({required this.statusCode, this.registrationResponse, this.body});
}
