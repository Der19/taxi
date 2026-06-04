import 'package:bloc/bloc.dart';
import 'package:ddtransfer_test/Models/taxiClient/map_errors_handler.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';

part 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  MapCubit() : super(MapInitial());

  // Controller de la Google Map
  GoogleMapController? mapController;

  /// Vérifie la permission de géolocalisation
  geolocationPermissionCheck() async {
    emit(MapCheckingPermission());
    String result = await MapErrorHandler().checkPermission();
    if (result.isNotEmpty) {
      emit(MapPermissionError(errorMessage: result));
    } else {
      emit(MapOK());
    }
  }

  /// Stocke le controller
  void setMapController(GoogleMapController controller) {
    mapController = controller;
  }

  /// Centre la carte sur une position donnée et émet un état MapCentered
  void setInitialPosition(double lat, double lng) {
    emit(MapCentered(lat: lat, lng: lng));

    // Si la map est déjà créée, on peut déplacer la caméra directement
    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newLatLng(LatLng(lat, lng)),
      );
    }
  }

  /// Déclenche l'état picking
  void pickingFromMap() {
    emit(MapPicking());
    Logger().e("MapPicking emitted");
  }

  /// Déclenche l'état picked
  void pickedFromMap() {
    emit(MapPicked());
    Logger().e("MapPicked emitted");
  }
}
