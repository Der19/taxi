
class ListQuartier {
  int? id;
  String? nom;
  String? code;
  int? ville;
  String? villeNom;

  ListQuartier({
    this.id,
    this.code,
    this.nom,
    this.ville,
    this.villeNom
  });

  factory ListQuartier.fromJson(Map<String, dynamic> json) {
    return ListQuartier(
      id: json['id'],
      code: json['code'],
      nom: json['nom'],
      ville: json['ville'],
      villeNom: json['ville_nom'],

    );
  }
  Map<String, dynamic> toJson() => {
    "id": id,
    "ville": ville,
    "nom": nom,
    "code": code,
    "ville_nom": villeNom,
  };
}