class VehiculeRequest {
  final String typeVehicule;
  final String marque;
  final String modele;
  final int nombrePlaces;
  final int annee;
  final String matricule;
  final String couleur;


  VehiculeRequest({
    required this.typeVehicule,
    required this.marque,
    required this.modele,
    required this.nombrePlaces,
    required this.annee,
    required this.matricule,
    required this.couleur,
  });

  Map<String, dynamic> toJson() {
    return {
      "typeVehicule": typeVehicule,
      "marque": marque,
      "modele": modele,
      "nombrePlaces": nombrePlaces,
      "annee": annee,
      "matricule": matricule,
      "couleur": couleur
    };
  }
}
