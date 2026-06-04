// import 'dart:convert';
//
// import 'package:ddtransfer_test/Interfaces/Ecommerce/TaxiClient/adress_filling.dart';
// import 'package:http/http.dart' as http;
// import 'package:ddtransfer_test/Models/taxiClient/custom_position_dto.dart';
//
//
// class GooglePlacesService {
//   final String apiKey;
//
//   GooglePlacesService(this.apiKey);
//
//   Future<List<PlaceSuggestion>> autocomplete(String input) async {
//     final url =
//         "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=$apiKey&components=country:sn";
//
//     final response = await http.get(Uri.parse(url));
//
//     if (response.statusCode != 200) return [];
//
//     final json = jsonDecode(response.body);
//
//     final predictions = json['predictions'] as List;
//
//     return predictions.map((p) {
//       return PlaceSuggestion(
//         description: p['description'],
//         placeId: p['place_id'],
//       );
//     }).toList();
//   }
//
//
//
//   Future<CustumPostionDto> getPlaceDetails(String placeId) async {
//     final url = Uri.parse(
//       'https://maps.googleapis.com/maps/api/place/details/json'
//           '?place_id=$placeId&fields=geometry,name,formatted_address&key=$apiKey',
//     );
//
//     final response = await http.get(url);
//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       final location = data['result']['geometry']['location'];
//       return CustumPostionDto(
//         latitude: location['lat'],
//         longitude: location['lng'],
//         adresse: data['result']['formatted_address'],
//       );
//     } else {
//       throw Exception('Erreur lors de la récupération des détails du lieu');
//     }
//   }
//
//
// }
