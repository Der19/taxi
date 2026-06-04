import 'package:flutter/material.dart';


class ServiceModel {
  /// Image associated with the service (e.g., "wv" for Wave).
  final String img;

  /// Display name of the service (e.g., "Wave").
  final String libelle;

  /// Unique identifier of the service (e.g., "om" for Orange Money).
  final String id;

  /// Indicates if the service is currently selected.
  bool isTheChosenOne;

  /// the color (e.g., "blue" for wave).
  final Color color;


  ServiceModel({
    required this.img,
    required this.id,
    required this.libelle,
    required this.color,
    this.isTheChosenOne = false,
  }) {
    if (img.isEmpty || id.isEmpty || libelle.isEmpty) {
      throw ArgumentError('All fields are required and cannot be empty.');
    }
  }


  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'img': img,
      'libelle': libelle,
      'id': id,
      'color': color,
      'isTheChosenOne': isTheChosenOne,
    };
  }

  // Create from Map
  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    return ServiceModel(
      img: map['img'],
      libelle: map['libelle'],
      id: map['id'],
      color: map['color'],
      isTheChosenOne: map['isTheChosenOne'] ?? false,
    );
  }
}
