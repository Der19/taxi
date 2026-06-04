import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';

class MapService {
  Position? _currentLocation;

  // Récupérer la position actuelle de l'utilisateur
  Future<Position?> _initCurrentLocation() async {
    _currentLocation = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.bestForNavigation,
    );
    return _currentLocation;
  }

  // Récupérer la position actuelle de l'utilisateur de manière sécurisée en vérifiant et en demandant les autorisations
  Future<Position?> fetchUserLocation() async {
    // Vérifier si le service de localisation est activé
    bool isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
    Logger().d("Service de localisation activé : $isLocationServiceEnabled");

    if (!isLocationServiceEnabled) {
      return Future.error('Les services de localisation sont désactivés.');
    }

    // Service de localisation activé, continuer avec la vérification des autorisations
    var locationPermissionStatus = await Permission.location.status;
    Logger().d("Statut de l'autorisation de localisation : $locationPermissionStatus");

    if (locationPermissionStatus == PermissionStatus.granted) {
      // L'autorisation de localisation est déjà accordée, récupérer la position actuelle
      return _initCurrentLocation();
    } else if (locationPermissionStatus == PermissionStatus.denied) {
      // L'autorisation de localisation est refusée, demander l'autorisation à l'utilisateur
      var status = await Permission.location.request();
      if (status == PermissionStatus.granted) {
        // Autorisation accordée, récupérer la position actuelle
        return _initCurrentLocation();
      } else {
        Logger().e("Autorisation refusée");
        return Future.error('Autorisation refusée.');
      }
    } else {
      // Le statut de l'autorisation de localisation n'est pas déterminé (première demande), demander l'autorisation
      var status = await Permission.location.request();
      if (status == PermissionStatus.granted) {
        // Autorisation accordée, récupérer la position actuelle
        return _initCurrentLocation();
      } else {
        Logger().e("Autorisation refusée");
        return Future.error('Autorisation refusée.');
      }
    }
  }
}
