class Categorie {
  final int id;
  final String name;
  final String description;
  final int? parent; // nullable, car parfois c’est null
  final bool isActive;
  final List<Categorie> subcategories;

  Categorie({
    required this.id,
    required this.name,
    required this.description,
    this.parent,
    required this.isActive,
    required this.subcategories,
  });

  factory Categorie.fromJson(Map<String, dynamic> json) {
    return Categorie(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      parent: json['parent'],
      isActive: json['is_active'] ?? false,
      subcategories: (json['subcategories'] as List<dynamic>?)
          ?.map((sub) => Categorie.fromJson(sub))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "description": description,
      "parent": parent,
      "is_active": isActive,
      "subcategories": subcategories.map((sub) => sub.toJson()).toList(),
    };
  }
}
