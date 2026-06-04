// part of 'map_cubit.dart';
//
// @immutable
// sealed class MapState {}
//
// final class MapInitial extends MapState {}
//
//
// final class MapCheckingPermission extends MapState {}
// final class MapOK extends MapState {}
// final class MapPicking extends MapState {}
// final class MapPicked extends MapState {}
//
// final class MapPermissionError extends MapState {
//   final String errorMessage;
//   MapPermissionError({required this.errorMessage});
// }



part of 'map_cubit.dart';

@immutable
abstract class MapState {}

class MapInitial extends MapState {}

class MapCheckingPermission extends MapState {}

class MapPermissionError extends MapState {
  final String errorMessage;
  MapPermissionError({required this.errorMessage});
}

class MapOK extends MapState {}

class MapPicking extends MapState {}

class MapPicked extends MapState {}

// Nouvel état pour centrer la carte sur une position donnée
class MapCentered extends MapState {
  final double lat;
  final double lng;

  MapCentered({required this.lat, required this.lng});
}
