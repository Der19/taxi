class Livraison {
  int? id; // si ton API renvoie l'id de la livraison
  int? commandeId;
  int? livreur; // id du livreur (ForeignKey)
  String? livreurNom;
  String? livreurTelephone;
  String? choixPayment;
  String? image; // URL de l'image envoyée par Django
  String? position;
  String? statut; // en_attente, livree, canceled
  DateTime? dateAction;
  String? commentaire;

  Livraison({
    this.id,
    this.commandeId,
    this.livreur,
    this.livreurNom,
    this.livreurTelephone,
    this.choixPayment = "inconnu",
    this.image,
    this.position,
    this.statut,
    this.dateAction,
    this.commentaire,
  });

  /// ====== FROM JSON ======
  factory Livraison.fromJson(Map<String, dynamic> json) {
    return Livraison(
      id: json["id"],
      commandeId: json["commande_id"],
      livreur: json["livreur"],
      livreurNom: json["livreur_nom"],
      livreurTelephone: json["livreur_telephone"],
      choixPayment: json["choix_payment"] ?? "inconnu",
      image: json["image"], // ex: "http://server/media/livraisons/xxx.jpg"
      position: json["position"],
      statut: json["statut"],
      dateAction: json["date_action"] != null
          ? DateTime.parse(json["date_action"])
          : null,
      commentaire: json["commentaire"],
    );
  }

  /// ====== TO JSON ======
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "commande_id": commandeId,
      "livreur": livreur,
      "livreur_nom": livreurNom,
      "livreur_telephone": livreurTelephone,
      "choix_payment": choixPayment,
      "image": image,
      "position": position,
      "statut": statut,
      "date_action": dateAction?.toIso8601String(),
      "commentaire": commentaire,
    };
  }


  @override
  String toString() {
    return "Livraison(id: $id, commandeId: $commandeId, livreur: $livreur, livreurNom: $livreurNom, livreurTelephone: $livreurTelephone, "
        "choixPayment: $choixPayment, image: $image, position: $position, statut: $statut, dateAction: $dateAction, commentaire: $commentaire)";
  }

}
