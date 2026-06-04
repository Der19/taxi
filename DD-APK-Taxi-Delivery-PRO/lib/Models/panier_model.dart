
import 'package:ddtransfer_test/Models/produit.dart';

class PanierModel{
  int? id;
  Produit? produit;
  int? quantite;

  PanierModel({
    this.id,
    this.produit,
    this.quantite,
  });

  factory PanierModel.fromJson(Map<String, dynamic> json) {
    return PanierModel(
      id: json['id'],
      produit: json['produit'],
      quantite: json['quantite'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "produit": produit?.id,
      "quantite": quantite,
    };
  }
}