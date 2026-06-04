// import 'package:dd_taxi/models/dtos/position_sender_dto.dart';
import '../../../../Models/taxiClient/position_sender_dto.dart';
// import 'package:dd_taxi/socket/web_socket.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:location/location.dart';
import 'package:logger/logger.dart';

class SocketController extends GetxController {
  // Objet observables pour la mise à jour de la localisation
  final _locationUpdateDto = LocationUpdateDto(
    messageType: "location_update",
    latitude: 0.0,
    longitude: 0.0,
    heading: 0.0,
    phone: 0, // Définir une valeur par défaut pour le téléphone
  ).obs;

  final _locationUpdated = LocationUpdateDto(
    messageType: "location_update",
    latitude: 0.0,
    longitude: 0.0,
    heading: 0.0,

    phone: 0, // Définir une valeur par défaut pour le téléphone
  ).obs;

  // Getters
  Rx<LocationUpdateDto> get locationUpdateDto => _locationUpdateDto;
  Rx<LocationUpdateDto> get locationUpdated => _locationUpdated;

  // Méthode pour mettre à jour la localisation de l'utilisateur tout ceux qui ont besoin de ceci vont l'ecouter
  void updateLocation(LocationData locationData) {

    _locationUpdateDto.update((val) {
      val!.latitude = locationData.latitude!;
      val.longitude = locationData.longitude!;
      val.heading = locationData.heading;
      val.phone = int.parse(Hive.box("account_data").get("phone"));
    });
  }

  // Méthode pour mettre à jour les localisations reçue depuis le serveur , tout ceux qui ont besoin de ceci vont ecouter le getter _locationUpdated.
  void updateLocationUpdated(LocationData locationData, int telPhone) {
    _locationUpdated.update((val) {
      val!.latitude = locationData.latitude!;
      val.longitude = locationData.longitude!;
      val.phone = telPhone;
      val.heading = locationData.heading;
    });
  }
}
