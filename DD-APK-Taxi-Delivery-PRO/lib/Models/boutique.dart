
class Boutique {
  final int? id;
  final String nom;
  final String? adresse;
  final String? ville;
  final String? telephone;
  final String? email;
  final String? proprietaire;
  final bool? isActive;
  final String? logoUrl;
  final String? position;
  final String? qrCode;

  Boutique({
    this.id,
    required this.nom,
    this.adresse,
    this.ville,
    this.telephone,
    this.email,
    this.proprietaire,
    this.isActive,
    this.logoUrl,
    this.position,
    this.qrCode
  });

  factory Boutique.fromJson(Map<String, dynamic> json) {
    return Boutique(
      id: json['id'] ?? 0,
      nom: json['nom'] ?? '',
      adresse: json['adresse'] ?? '',
      ville: json['ville'] ?? '',
      telephone: json['telephone'] ?? '',
      email: json['email'] ?? '',
      proprietaire: json['proprietaire'] ?? '',
      isActive: json['is_active'] ?? false,
      logoUrl: json['logo_url'] ?? '',
      position: json['position'] ?? '',
      qrCode: json['qr_code'] ?? '',

    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "nom": nom,
      "adresse": adresse,
      "ville": ville,
      "telephone": telephone,
      "email": email,
      "proprietaire": proprietaire,
      "is_active": isActive,
      "logo_url": logoUrl,
      "position": position,
      "qr_code": qrCode,
    };
  }

  @override
  String toString() {
    return 'Boutique(id: $id, nom: $nom, adresse: $adresse, tel: $telephone, ville: $ville, email: $email)';
  }
}


// class LogoUrl {
//   final int id;
//   final String image;
//
//   LogoUrl({
//     required this.id,
//     required this.image,
//   });
//
//   factory LogoUrl.fromJson(Map<String, dynamic> json) {
//     return LogoUrl(
//       id: json['id'],
//       image: json['image'],
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       "id": id,
//       "image": image,
//     };
//   }
// }
