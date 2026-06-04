class LieuRetrait {
  int? id;
  String? nom;
  String? adresse;
  int? quartier; // 👈 juste l'ID du quartier
  String? quartierNom;

  LieuRetrait({
    this.id,
    this.nom,
    this.adresse,
    this.quartier,
    this.quartierNom,
  });

  factory LieuRetrait.fromJson(Map<String, dynamic> json) {
    return LieuRetrait(
      id: json['id'],
      nom: json['nom'],
      adresse: json['adresse'],
      quartier: json['quartier'], // 👈 entier
      quartierNom: json['quartier_nom'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'adresse': adresse,
      'quartier': quartier,
      'quartier_nom': quartierNom,
    };
  }
}
