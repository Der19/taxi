
import 'package:ddtransfer_test/Models/produit.dart';

class Reduction{
  int? id;
  int? produit;
  String? produitNom;
  String? pourcentage;
  String? montant;
  DateTime? dateDebut;
  DateTime? dateFin;


  Reduction({
    this.id,
    this.produit,
    this.produitNom,
    this.pourcentage,
    this.montant,
    this.dateDebut,
    this.dateFin
  });

  factory Reduction.fromJson(Map<String, dynamic> json) {
    return Reduction(
      id: json['id'],
      produit: json['produit'],
      produitNom: json['produit_nom'] ?? '',
      pourcentage: json['pourcentage'] ?? '0',
      montant: json['montant'] ?? '0',
      dateDebut: json['date_debut'] != null
          ? DateTime.parse(json['date_debut'])
          : null,
      dateFin: json['date_fin'] != null
          ? DateTime.parse(json['date_fin'])
          : null,
    );
  }

  @override
  String toString() {
    return '$produitNom ($pourcentage%)';
  }


  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "produit_nom": produitNom,
      "produit": produit,
      "pourcentage": pourcentage,
      "montant": montant,
      "date_debut": dateDebut,
      "date_fin": dateFin,
    };
  }
}