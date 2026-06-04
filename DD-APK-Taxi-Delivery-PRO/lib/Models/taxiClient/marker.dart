
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MarkerWithTimestamp {
  MarkerWithTimestamp({
    required this.marker,
    required this.lastUpdateTime,
  });

  Marker marker;
  DateTime lastUpdateTime;
}
