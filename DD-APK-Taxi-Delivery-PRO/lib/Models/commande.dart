import 'dart:convert';

import 'package:ddtransfer_test/Models/ligneCommande.dart';

class Commande {
  final int? id;
  final String? code;
  String? status;
  final String? statusDisplay;
  final String? paymentMethod;
  final String? paymentStatus;
  final double? total_amount;
  final double? shippingAmount;
  final double? montantLivraison;
  final double? discountAmount;
  final double? totalAfterDiscount;
  final String? createdAt;
  final String? updatedAt;
  final String? etat;
  final bool? transactionApprouvee;
  final int? boutique;
  final String? boutiqueNom;
  final int? user;
  final int? coupon;
  final int? ddbankTransaction;
  final int? lieu_retrait;
  final String? lieu_retrait_nom;
  final String? lieuRetraitAdresse;
  final String? nom_destinataire;
  final String? contact_livraison;
  final bool? archived;
  final List<LigneCommande>? lignes;

  Commande({
    this.id,
    this.code,
    this.status,
    this.statusDisplay,
    this.paymentMethod,
    this.paymentStatus,
    this.total_amount,
    this.shippingAmount,
    this.montantLivraison,
    this.discountAmount,
    this.totalAfterDiscount,
    this.createdAt,
    this.updatedAt,
    this.etat,
    this.transactionApprouvee,
    this.boutique,
    this.boutiqueNom,
    this.user,
    this.coupon,
    this.ddbankTransaction,
    this.lieu_retrait,
    this.lieu_retrait_nom,
    this.lieuRetraitAdresse,
    this.nom_destinataire,
    this.contact_livraison,
    this.archived,
    this.lignes
  });

  Map<String, dynamic> toJson() {
    return {
      "boutique": boutique,
      "user": user,
      "coupon": coupon,
      "lieu_retrait": lieu_retrait,
      "lieu_retrait_nom": lieu_retrait_nom,
      "nom_destinataire": nom_destinataire,
      "contact_livraison": contact_livraison,
      "payment_method": paymentMethod,
      "status": status,
      "etat": etat,
      "archived": archived,

    };
  }

  factory Commande.fromJson(Map<String, dynamic> json) {
    return Commande(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      status: json['status'] ?? '',
      statusDisplay: json['status_display'] ?? '',
      paymentMethod: json['payment_method'] ?? 'cash',
      paymentStatus: json['payment_status'] ?? '',
      total_amount: double.tryParse(json['total_amount'].toString()) ?? 0.0,
      shippingAmount: double.tryParse(json['shipping_amount'].toString()) ?? 0.0,
      montantLivraison: double.tryParse(json['montant_livraison'].toString()) ?? 0.0,
      discountAmount: double.tryParse(json['discount_amount'].toString()) ?? 0.0,
      totalAfterDiscount: double.tryParse(json['total_after_discount'].toString()) ?? 0.0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      etat: json['etat'] ?? '',
      transactionApprouvee: json['transaction_approvee'] ?? false,
      boutique: json['boutique'],
      boutiqueNom: json['boutique_nom'],
      user: json['user'],
      coupon: json['coupon'],
      ddbankTransaction: json['ddbank_transaction'],
      lieu_retrait: json['lieu_retrait'],
      lieu_retrait_nom: json['lieu_retrait_nom'],
      lieuRetraitAdresse: json['lieu_retrait_adresse'],
      nom_destinataire: json['nom_destinataire'],
      contact_livraison: json['contact_livraison'],
      archived: json['archived'] ?? false,
      lignes: (json['lignes'] as List<dynamic>?)
          ?.map((ligne) => LigneCommande.fromJson(ligne))
          .toList() ??
          [],
    );
  }
}
