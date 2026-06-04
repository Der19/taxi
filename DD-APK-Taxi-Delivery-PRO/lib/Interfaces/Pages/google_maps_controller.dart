import 'package:google_maps_flutter/google_maps_flutter.dart';

class GoogleMapsController {
  static final GoogleMapsController instance =
  GoogleMapsController._internal();

  GoogleMapsController._internal();

  LatLng? destination;
  Function(LatLng)? onDestinationSelected;

  void setDestination(LatLng dest) {
    destination = dest;
    if (onDestinationSelected != null) {
      onDestinationSelected!(dest);
    }
  }
}
