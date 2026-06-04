// // import 'package:dd_taxi/constants/app_colors.dart';
// // import 'package:dd_taxi/constants/app_constants.dart';
// // import 'package:dd_taxi/constants/app_theme.dart';
// // import 'package:dd_taxi/pages/Home/Maps/map_adresse_picker.dart';
// // import 'package:dd_taxi/pages/Home/Maps/map_components/pickUpAddressFromMapBottomSheet.dart';
// // import 'package:dd_taxi/pages/Home/Maps/map_components/some_components.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/TaxiClient/map_adress_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
//
// import '../../../Models/taxiClient/cubit/map_cubit.dart';
// import 'package:provider/provider.dart';
//
// class PickFromMap extends StatefulWidget {
//
//   final double? initialLat;
//   final double? initialLng;
//
//   const PickFromMap({super.key, this.initialLat, this.initialLng});
//
//   @override
//   State<PickFromMap> createState() => _PickFromMapState();
// }
//
// class _PickFromMapState extends State<PickFromMap> {
//
//
//   // final mapCubit = Provider.of<MapCubit>(context, listen: false);
//
//
//   void initState() {
//     super.initState();
//     // _initializeMap();
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//
//     final mapCubit = Provider.of<MapCubit>(context, listen: false);
//
//
//     if (widget.initialLat != null && widget.initialLng != null) {
//       debugPrint('   ((((((((((((((((   celui de pick_from_map   )))))))))))');
//       debugPrint('   ((((((((((((((((   ${widget.initialLat}   ,  ${widget.initialLng}  )))))))))))');
//
//
//       late CameraPosition _initialCameraPosition = CameraPosition(
//         // target: LatLng(14.716677, -17.467686), widget.initialLat!, widget.initialLng!// Dakar (fallback)
//         target: LatLng(widget.initialLat!, widget.initialLng!),// Dakar (fallback)
//         zoom: 15,
//       );
//
//     }
//
//     // return SafeArea(
//     //   child: Scaffold(
//     //     //Pour eviter que la map ne saute quand le clavier apparait
//     //     resizeToAvoidBottomInset: false,
//     //     body: Column(
//     //       children: [
//     //         Expanded(
//     //           child: MapPicker(),
//     //         ),
//     //         // Container(
//     //           // child: PickedAddressInput(),
//     //         // ),
//     //       ],
//     //     ),
//     //   ),
//     // );
//
//
//     return SafeArea(
//       child: Scaffold(
//         resizeToAvoidBottomInset: false, // pour éviter que la map ne saute quand le clavier apparait
//         body: Column(
//           children: [
//             Expanded(
//               child: GoogleMap(
//                 initialCameraPosition: CameraPosition(
//                   target: LatLng(widget.initialLat!, widget.initialLng!),
//                   zoom: 15,
//                 ),
//                 onMapCreated: (controller) {
//                   mapCubit.setMapController(controller);
//                   mapCubit.setInitialPosition(widget.initialLat!, widget.initialLng!);
//                 },
//                 markers: {
//                   Marker(
//                     markerId: MarkerId('selected'),
//                     position: LatLng(widget.initialLat!, widget.initialLng!),
//                   ),
//                 },
//               ),
//             ),
//             // Si tu veux garder PickedAddressInput(), tu peux le décommenter ici
//             // Container(
//             //   child: PickedAddressInput(),
//             // ),
//           ],
//         ),
//       ),
//     );
//   }
// }
