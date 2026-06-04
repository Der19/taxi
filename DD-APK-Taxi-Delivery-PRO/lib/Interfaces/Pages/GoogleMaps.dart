import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:hive/hive.dart';

import '../../Constants/app_constants.dart';
import 'google_maps_controller.dart';

class GoogleMaps extends StatefulWidget {

  final double? initialLat;
  final double? initialLng;

  const GoogleMaps({Key? key, this.initialLng, this.initialLat}) : super(key: key);

  @override
  _GoogleMapsState createState() => _GoogleMapsState();
}

class _GoogleMapsState extends State<GoogleMaps> with AutomaticKeepAliveClientMixin {

  Box? loginBox;
  Box? accountBox;
  Marker? _driverMarker;

  final Completer<GoogleMapController> _mapController = Completer();
  LocationData? _currentLocation;
  StreamSubscription<LocationData>? locationSubscription;
  final Location _locationService = Location();
  BitmapDescriptor currentLocationIcon = BitmapDescriptor.defaultMarker;
  bool _permissionGranted = false;
  bool _serviceEnabled = false;

  late CameraPosition _initialCameraPosition = const CameraPosition(
    target: LatLng(14.716677, -17.467686), // Dakar (fallback)
    zoom: 14,
  );


  Set<Polyline> _polylines = {};
  List<LatLng> _polylineCoordinates = [];
  PolylinePoints polylinePoints = PolylinePoints();

  final String googleApiKey = "AIzaSyAxWxjwhLCUJojuE3-UW9xfJVP9vTxvqFs";


  Future<void> _drawRoute(LatLng origin, LatLng destination) async {
    print('                 🚀 _drawRoute appelée              ');
    print('Origin: $origin');
    print('Destination: $destination');

    _polylineCoordinates.clear();

    final PolylineResult result =
    await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(origin.latitude, origin.longitude),
        destination: PointLatLng(destination.latitude, destination.longitude),
        // travelMode: TravelMode.driving,
        mode: TravelMode.driving,
      ),
      googleApiKey: googleApiKey,
    );

    print('                     #############################################################################################              ');

    print('Status: ${result.status}');
    print('ErrorMessage: ${result.errorMessage}');
    print('Points reçus: ${result.points.length}');

    if (result.points.isNotEmpty) {
      for (final point in result.points) {
        _polylineCoordinates.add(
          LatLng(point.latitude, point.longitude),
        );
      }

      setState(() {
        _polylines = {
          Polyline(
            polylineId: const PolylineId('route'),
            color: Colors.red, // 🔴 ROUGE
            width: 6,
            points: _polylineCoordinates,
          ),
        };
      });


      print('  Points reçus: ${result.points.length}');
      // print('Erreur API: ${result.errorMessage}');

    } else {
      print('❌ Aucun point retourné');
      print(result.errorMessage);
    }
  }


  Future<void> _fitMapToPolyline() async {
    if (_polylineCoordinates.isEmpty) return;

    final controller = await _mapController.future;

    double minLat = _polylineCoordinates.first.latitude;
    double maxLat = _polylineCoordinates.first.latitude;
    double minLng = _polylineCoordinates.first.longitude;
    double maxLng = _polylineCoordinates.first.longitude;

    for (final p in _polylineCoordinates) {
      minLat = minLat < p.latitude ? minLat : p.latitude;
      maxLat = maxLat > p.latitude ? maxLat : p.latitude;
      minLng = minLng < p.longitude ? minLng : p.longitude;
      maxLng = maxLng > p.longitude ? maxLng : p.longitude;
    }

    controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        80,
      ),
    );
  }


  void _showItinerary() async {
   print('  showItinery  appele  !   ');

    if (_currentLocation == null) return;

    final origin = LatLng(
      _currentLocation!.latitude!,
      _currentLocation!.longitude!,
    );

    final destination = const LatLng(
      14.723712,
      -17.494233,
    );

    await _drawRoute(origin, destination);
    await _fitMapToPolyline();
  }


  Future<void> initHive() async {
    await Hive.initFlutter(); // si Hive n'est pas initialisé globalement
    loginBox = await Hive.openBox("login_data");
    accountBox = await Hive.openBox("account_data");
  }

    @override
  void initState() {
    super.initState();
    initHive();
    _initializeMap();

      if (widget.initialLat != null && widget.initialLng != null) {
        print('   ((((((((((((((((   celui de Google Maps  )))))))))))');

        _initialCameraPosition = CameraPosition(
          target: LatLng(widget.initialLat!, widget.initialLng!),
          zoom: 16,
        );
      }

    GoogleMapsController.instance.onDestinationSelected = (LatLng dest) async {
      if (_currentLocation == null) return;

      final origin = LatLng(
        _currentLocation!.latitude!,
        _currentLocation!.longitude!,
      );

      await _drawRoute(origin, dest);
      await _fitMapToPolyline();
    };


    Timer.periodic(const Duration(seconds: 3), (timer) async {
      final driverPos = await getDriverPosition();

      setState(() {
        _driverMarker = Marker(
          markerId: const MarkerId("driver"),
          position: driverPos,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: "Livreur"),
        );
      });
    });

  }

  @override
  void dispose() {
    // Annuler l'écoute pour éviter les appels à setState après la destruction
    locationSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    // Vérifier si le service de localisation est activé
    _serviceEnabled = await _locationService.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await _locationService.requestService();
      if (!_serviceEnabled) return;
    }

    // Vérifier les permissions
    PermissionStatus permission = await _locationService.hasPermission();
    if (permission == PermissionStatus.denied) {
      permission = await _locationService.requestPermission();
      if (permission != PermissionStatus.granted) return;
    }

    _permissionGranted = true;

    // Récupérer la position actuelle
    final loc = await _locationService.getLocation();
    if (!mounted) return;
    setState(() {
      _currentLocation = loc;
    });

    // Écouter les changements de position
    locationSubscription = _locationService.onLocationChanged.listen((newLoc) {
      if (!mounted) return;

      setState(() {
        _currentLocation = newLoc;
      });

      sendLocationToServer(
        newLoc.latitude!,
        newLoc.longitude!,
      );
      debugPrint('######################## ${newLoc.longitude}  ${newLoc.latitude}');

    });

  }

  Future<LatLng> getDriverPosition() async {

    final token = loginBox?.get("token", defaultValue: "");
    if (token == null || token.isEmpty) {
      throw Exception("⚠️ Aucun token trouvé. Connexion requise.");
    }

    final response = await http.get(
      Uri.parse("${AppConstants.deliveryUrl}/driver/me/"),
      headers: {
        "Authorization": "Token $token",
      },
    );

    if (response.statusCode != 200) {
      print("Erreur HTTP : ${response.statusCode}");
      print("Body : ${response.body}");
      throw Exception("Impossible de récupérer les positions");
    }

    final data = jsonDecode(response.body);

    final driver = jsonDecode(response.body);
    debugPrint('######################## $driver');

    // Vérification si latitude ou longitude est null
    // final double? lat = driver["latitude"] != null ? driver["latitude"].toDouble() : null;
    // final double? lng = driver["longitude"] != null ? driver["longitude"].toDouble() : null;

    final double lat = driver["latitude"]?.toDouble() ?? 14.716677;
    final double lng = driver["longitude"]?.toDouble() ?? -17.467686;

    if (lat == null || lng == null) {
      // Si pas de position connue, renvoyer un fallback
      return const LatLng(14.716677, -17.467686); // Dakar par défaut
    }

    return LatLng(lat, lng);
  }



  Future<void> sendLocationToServer(double lat, double lng) async {
    final token = loginBox?.get("token", defaultValue: "");
    final response = await http.post(
      Uri.parse("${AppConstants.deliveryUrl}/update_location/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Token $token",
      },
      body: jsonEncode({"latitude": lat, "longitude": lng}),
    );

    debugPrint("Send location response: ${response.statusCode} - ${response.body}");
  }



  Future<void> _moveToMyLocation() async {
    if (_currentLocation == null || !_mapController.isCompleted) return;
    final controller = await _mapController.future;
    controller.animateCamera(CameraUpdate.newLatLngZoom(
      LatLng(_currentLocation!.latitude!, _currentLocation!.longitude!),
      16.0,
    ));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            zoomControlsEnabled: false,
            myLocationEnabled: true,
            compassEnabled: true,
            mapType: MapType.normal,
            onMapCreated: (controller) {
              _mapController.complete(controller);
            },
            initialCameraPosition: CameraPosition(
              target: _currentLocation != null
                  ? LatLng(_currentLocation!.latitude!, _currentLocation!.longitude!)
                  : const LatLng(14.6928, -17.4467), // Dakar par défaut
              zoom: 14.0,
            ),
            // markers: _currentLocation != null
            //     ? {
            //   Marker(
            //     markerId: const MarkerId('user_location'),
            //     position: LatLng(
            //       _currentLocation!.latitude!,
            //       _currentLocation!.longitude!,
            //     ),
            //     icon: currentLocationIcon,
            //   ),
            // }

            markers: {
              if (_currentLocation != null)
                Marker(
                  markerId: const MarkerId('origin'),
                  position: LatLng(
                    _currentLocation!.latitude!,
                    _currentLocation!.longitude!,
                  ),
                  infoWindow: const InfoWindow(title: 'Ma position'),
                ),

              if (_driverMarker != null) _driverMarker !,
              const Marker(
                markerId: MarkerId('destination'),
                position: LatLng(14.723712, -17.494233),
                infoWindow: InfoWindow(title: 'Destination'),
              ),
            },
            polylines: _polylines,
          ),

          Positioned(
            bottom: 40,
            right: 20,
            child: FloatingActionButton(
              backgroundColor: Colors.white,
              // onPressed: _moveToMyLocation,
              onPressed: () {
                print('🔥 BOUTON CLIQUÉ');
                _showItinerary();
              },

              child: const Icon(Icons.my_location, color: Colors.blue),
            ),
          ),

        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
