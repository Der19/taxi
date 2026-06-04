import 'package:location/location.dart' as LOC;
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';

class MapErrorHandler {
  // Pour vérifier les autorisations et l'accès à la géolocalisation

  Future<String> checkPermission() async {
    try {
      LOC.Location location = LOC.Location();
      //   location.enableBackgroundMode(enable: true);

      // Vérifier si le service de localisation est activé
      bool isLocationServiceEnabled =
      await Geolocator.isLocationServiceEnabled();
      Logger().d("Service de localisation activé : $isLocationServiceEnabled");

      if (!isLocationServiceEnabled) {
        bool isLocationServiceEnabled = await location.requestService();
        if (!isLocationServiceEnabled) {
          return ('Les services de localisation sont désactivés.');
        }
      }

      // Service de localisation activé, continuer avec la vérification des autorisations
      var locationPermissionStatus = await Permission.location.status;
      Logger().d(
          "Statut de l'autorisation de localisation : $locationPermissionStatus");

      if (locationPermissionStatus == PermissionStatus.granted) {
        // L'autorisation de localisation est déjà accordée, récupérer la position actuelle
        return "";
      } else if (locationPermissionStatus == PermissionStatus.denied) {
        // L'autorisation de localisation est refusée, demander l'autorisation à l'utilisateur
        var status = await Permission.location.request();
        if (status == PermissionStatus.granted) {
          // Autorisation accordée, récupérer la position actuelle
          return "";
        } else {
          Logger().e("Autorisation refusée");
          return ('Autorisation refusée.');
        }
      } else {
        // Le statut de l'autorisation de localisation n'est pas déterminé (première demande), demander l'autorisation
        var status = await Permission.location.request();
        if (status == PermissionStatus.granted) {
          // Autorisation accordée, récupérer la position actuelle
          return "";
        } else {
          Logger().e("Autorisation refusée");
          return ('Autorisation refusée.');
        }
      }
    } catch (e) {
      // Gérer les exceptions ici
      print(
          'Une erreur s\'est produite lors de la vérification des autorisations : $e');
      return ""; // Retourner une valeur d'erreur
    }
  }
}
