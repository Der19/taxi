import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../Shared_Configs/shared_config.dart';

class Coupon {
  int? id;
  String code;
  String? description;
  String discountType;
  double amount;
  DateTime validFrom;
  DateTime validTo;
  bool active;
  int? usageLimit;
  int usedCount;
  int? produit;
  int? createdBy;

  Coupon({
    this.id,
    required this.code,
    this.description,
    required this.discountType,
    required this.amount,
    required this.validFrom,
    required this.validTo,
    required this.active,
    this.usageLimit,
    required this.usedCount,
    this.produit,
    this.createdBy,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'],
      code: json['code'],
      description: json['description'],
      discountType: json['discount_type'],
      amount: double.parse(json['amount'].toString()),
      validFrom: DateTime.parse(json['valid_from']),
      validTo: DateTime.parse(json['valid_to']),
      active: json['active'],
      usageLimit: json['usage_limit'],
      usedCount: json['used_count'] ?? 0,
      produit: json['produit'],
      createdBy: json['created_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'code': code,
      if (description != null) 'description': description,
      'discount_type': discountType,
      'amount': amount.toString(),
      'valid_from': validFrom.toIso8601String(),
      'valid_to': validTo.toIso8601String(),
      'active': active,
      if (usageLimit != null) 'usage_limit': usageLimit,
      'used_count': usedCount,
      if (produit != null) 'produit': produit,
      if (createdBy != null) 'created_by': createdBy,
    };
  }

  bool get isValid {
    final now = DateTime.now();
    return active &&
        now.isAfter(validFrom) &&
        now.isBefore(validTo) &&
        (usageLimit == null || usedCount < usageLimit!);
  }

  double calculateDiscount(double totalAmount) {
    if (!isValid) return 0.0;

    switch (discountType) {
      case 'percent':
        return totalAmount * (amount / 100);
      case 'fixed':
        return amount;
      default:
        return 0.0;
    }
  }

  double getAmountAfterDiscount(double totalAmount) {
    return totalAmount - calculateDiscount(totalAmount);
  }

  String get discountTypeDisplay {
    switch (discountType) {
      case 'percent':
        return '${amount}%';
      case 'fixed':
        return '${amount} FCFA';
      default:
        return '${amount}';
    }
  }

  String get status {
    if (!active) return 'Inactif';
    if (DateTime.now().isAfter(validTo)) return 'Expiré';
    if (DateTime.now().isBefore(validFrom)) return 'Pas encore valide';
    if (usageLimit != null && usedCount >= usageLimit!) return 'Limite atteinte';
    return 'Valide';
  }

  static Future<Coupon?> getCouponByCode(String code) async {
    try {
      final response = await http.get(
        Uri.parse('${SharedConfig.BASE_URL}ddecommerce/coupons'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is List) {
          // 🔍 On nettoie et met tout en minuscule pour comparer sans erreur
          final cleanedCode = code.trim().toLowerCase();

          final filtered = data.firstWhere(
                (item) => (item['code'] as String).toLowerCase() == cleanedCode,
            orElse: () => null,
          );

          if (filtered != null) {
            debugPrint('✅ Coupon trouvé: ${filtered['code']}');
            return Coupon.fromJson(Map<String, dynamic>.from(filtered));
          } else {
            debugPrint('❌ Aucun coupon ne correspond au code $cleanedCode');
          }
        } else {
          debugPrint('⚠️ Format inattendu de la réponse : ${data.runtimeType}');
        }
      } else {
        debugPrint('Erreur HTTP: ${response.statusCode}');
      }

      return null;
    } catch (e) {
      debugPrint('Erreur lors de la récupération du coupon: $e');
      return null;
    }
  }


}
