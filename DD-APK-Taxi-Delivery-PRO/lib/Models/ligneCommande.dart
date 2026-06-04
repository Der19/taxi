class LigneCommande {
  final String? produitNom;
  final int? produit;
  final int? quantite;
  final double? prixUnitaire;
  final double? total;

  LigneCommande({
    this.produitNom,
    this.produit,
    this.quantite,
    this.prixUnitaire,
    this.total
  });

  Map<String, dynamic> toJson() {
    return {
      "produit_nom": produitNom,    // ⚠️ exactement ce que l'API attend
      "produit": produit,    // ⚠️ exactement ce que l'API attend
      "quantity": quantite,    // nom exact du serializer
      "prix_unitaire": prixUnitaire,      // nom exact du serializer
      "total": total
    };
  }

  factory LigneCommande.fromJson(Map<String, dynamic> json) {
    return LigneCommande(
      produitNom: json['produit_nom'] ?? '',
      produit: json['produit'] ?? 0,
      quantite: json['quantite'] ?? 0,
      prixUnitaire: (json['prix_unitaire'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}
