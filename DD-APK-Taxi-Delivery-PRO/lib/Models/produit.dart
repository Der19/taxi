import 'package:ddtransfer_test/Models/categorie.dart';

class Produit {
  final int id;
  final String name;
  final String description;
  final String price;
  final String prixActuel;
  final int stock;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? expirationDate; // nullable
  final String? imageUrl;
  final int boutique; // id boutique
  final String boutiqueNom;
  final List<int> categories; // liste d'IDs
  final List<Categorie> categoriesDetail; // liste des catégories détaillées

  Produit({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.prixActuel,
    required this.stock,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.expirationDate,
    this.imageUrl,
    required this.boutique,
    required this.boutiqueNom,
    required this.categories,
    required this.categoriesDetail,
  });

  factory Produit.fromJson(Map<String, dynamic> json) {
    return Produit(
      id: json['id'] ?? 0,
      name: json['name'] ?? "Sans nom",
      description: json['description'] ?? "Pas de description",
      price: json['price']?.toString() ?? "0",
      prixActuel: json['prix_actuel']?.toString() ?? "0",
      stock: json['stock'] ?? 0,
      isActive: json['is_active'] ?? false,
      createdAt: DateTime.tryParse(json['created_at'] ?? "") ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? "") ?? DateTime.now(),
      expirationDate: json['expiration_date'] != null
          ? DateTime.tryParse(json['expiration_date'])
          : null,
      imageUrl: json['image_url'] as String?,
      boutique: json['boutique'] ?? 0,
      boutiqueNom: json['boutique_nom'] ?? '',
      categories: json['categories'] != null
          ? List<int>.from(json['categories'])
          : [],
      categoriesDetail: json['categories_detail'] != null
          ? List<Categorie>.from(
          json['categories_detail'].map((c) => Categorie.fromJson(c)))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "description": description,
      "price": price,
      "prix_actuel": prixActuel,
      "stock": stock,
      "is_active": isActive,
      "created_at": createdAt.toIso8601String(),
      "updated_at": updatedAt.toIso8601String(),
      "expiration_date": expirationDate?.toIso8601String(),
      "image_url": imageUrl,
      "boutique": boutique,
      "boutique_nom": boutiqueNom,
      "categories": categories,
      "categories_detail":
      categoriesDetail.map((c) => c.toJson()).toList(),
    };
  }
}
