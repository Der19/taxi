// import 'dart:async';
// import 'dart:collection';
// import 'dart:convert';
// import 'dart:io';
// import 'dart:typed_data';
//
// import 'package:dd_taxi/Controller/MapsGetController/mapWebSocketController.dart';
// import 'package:dd_taxi/constants/app_constants.dart';
// import 'package:dd_taxi/models/dtos/custom_position_dto.dart';
// import 'package:dd_taxi/models/dtos/position_sender_dto.dart';
// import 'package:dd_taxi/pages/Home/Maps/cubit/map_cubit.dart';
// import 'package:dd_taxi/pages/Home/Maps/map_errors_handler.dart';
// import 'package:dd_taxi/socket/socket_service.dart';
// import 'package:get/get.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:location/location.dart';
// import 'package:web_socket_channel/io.dart';
// import 'package:web_socket_channel/status.dart' as status;
// import 'package:logger/logger.dart';
//
// var logger = Logger();
//
// class HydraSocketClient {
//   static HydraSocketClient? _instance;
//   static SocketService socketService = SocketService();
//
//   IOWebSocketChannel? _client;
//   bool _isConnected = false;
//   final _heartbeatInterval = 10;
//   final _reconnectIntervalS = 5;
//   int _reconnectCount = 120;
//   final _sendBuffer = Queue<String>();
//   Timer? heartBeatTimer, _reconnectTimer;
//
//   // Add a stream controller to notify listeners when data is received
//   final _dataController = StreamController<dynamic>.broadcast();
//
//   // Expose the stream for other classes to listen
//   Stream<dynamic> get onDataReceived => _dataController.stream;
//   bool get isConnected => _isConnected;
//
//   static HydraSocketClient? getInstance() {
//     if (_instance == null) {
//       _instance = HydraSocketClient();
//     }
//     return _instance;
//   }
//
//   connectToSocket() async {
//     logger.d('WEB SOCKET IS CONNECTING $_isConnected');
//
//     if (!_isConnected) {
//       String url = AppConstants.webSocketServerUrl;
//       WebSocket.connect(url).then((ws) {
//         _client = IOWebSocketChannel(ws);
//         logger.d('WEB SOCKET IS CONNECTED');
//
//         if (_client != null) {
//           _reconnectCount = 120;
//           _reconnectTimer?.cancel();
//           _client!.sink.add("Socket added");
//
//           _listenToMessage();
//           _isConnected = true;
//           _startHeartBeatTimer();
//
//           //Ecouter et Envoyer la position de l'utilisateur
//           socketService.startListeningToLocationUpdates(handleLocationUpdate);
//
//           while (_sendBuffer.isNotEmpty) {
//             String text = _sendBuffer.first;
//             _sendBuffer.remove(text);
//             push(text);
//           }
//         }
//       }).onError((error, stackTrace) {
//         logger.e(error);
//
//         disconnect();
//         _reconnect();
//       });
//     }
//   }
//
//   void handleLocationUpdate(LocationUpdateDto locationUpdate) {
//     //Envoyer la position de l'utilisateur
//     sendLocationUpdate(locationUpdate);
//   }
//
//   _reconnect() async {
//     if (!_isConnected &&
//         (_reconnectTimer == null || !_reconnectTimer!.isActive) &&
//         _reconnectCount > 0) {
//       logger.d('WEB SOCKET IS RECONNECTING');
//
//       _reconnectTimer = Timer.periodic(Duration(seconds: _reconnectIntervalS),
//               (Timer timer) async {
//             if (_reconnectCount == 0 || _client?.stream == null) {
//               _reconnectTimer?.cancel();
//               return;
//             }
//
//             await connectToSocket();
//
//             _reconnectCount--;
//           });
//     }
//   }
//
//   _listenToMessage() {
//     logger.d('WEB SOCKET IS LISTENING');
//
//     _client!.stream.listen(
//           (message) {
//         // Parse the received message as JSON
//         try {
//           LocationUpdateDto locationUpdateDto = LocationUpdateDto.fromJson(json.decode(message)) ;
//           logger.d('Received JSON data: $locationUpdateDto');
//
//           // Notify listeners when JSON data is received
//           _dataController.add(locationUpdateDto);
//         } catch (e) {
//           logger.e('Error parsing JSON: $e');
//         }
//       },
//       onDone: () {
//         if (_isConnected) {
//           disconnect();
//           _reconnect();
//         }
//         ;
//       },
//     );
//   }
//
//   bool? subscribe(String text, {bool unsubscribeAllSubscribed = false}) {
//     push(text);
//   }
//
// // sendLocationUpdate
//   void sendLocationUpdate(LocationUpdateDto locationUpdateDto) {
//     if (_isConnected) {
//       // Create a map representing the location update
//       Map<String, dynamic> locationUpdate = {
//         "message_type": "location_update",
//         "latitude": locationUpdateDto.latitude,
//         "longitude": locationUpdateDto.longitude,
//         "id": locationUpdateDto.phone,
//         "timestamp": locationUpdateDto.timestamp,
//       };
//
//       // Convert the map to a JSON string
//       String jsonMessage = json.encode(locationUpdate);
//
//       // Send the JSON message through the WebSocket channel
//       push(jsonMessage);
//     } else {
//       // If not connected, you might want to handle this case accordingly
//       // For example, you can queue the message to be sent when the connection is established
//       // If not connected, you might want to handle this case accordingly
//       // For example, you can queue the message to be sent when the connection is established
//       Logger().w(
//           'WebSocket is not connected. Queueing message: ${locationUpdateDto.latitude}, ${locationUpdateDto.longitude}, ${locationUpdateDto.phone}, ${locationUpdateDto.timestamp}');
//     }
//   }
//
//   _startHeartBeatTimer() {
//     heartBeatTimer =
//         Timer.periodic(Duration(seconds: _heartbeatInterval), (Timer timer) {
//           // _client!.sink?.add(SharedConfig().HeartBeat);
//         });
//   }
//
//   push(String text) {
//     if (_isConnected) {
//       _client!.sink.add(text);
//     } else
//       _sendBuffer.add(text);
//   }
//
//   void disconnect() {
//     _client!.sink.close(status.goingAway);
//     heartBeatTimer?.cancel();
//     _isConnected = false;
//
//     //  _reconnectTimer?.cancel();
//
//     // Close the stream controller to stop listening for messages
//     //  _dataController.close();
//
//     logger.d('WEB SOCKET IS DISCONNECTED');
//   }
//
//   int _fromBytesToInt32(List<int> elements) {
//     ByteBuffer buffer = new Int8List.fromList(elements).buffer;
//     ByteData byteData = new ByteData.view(buffer);
//     return byteData.getInt32(0);
//   }
//
//   int _fromBytesToInt64(List<int> elements) {
//     ByteBuffer buffer = new Int8List.fromList(elements).buffer;
//     ByteData byteData = new ByteData.view(buffer);
//     return byteData.getInt64(0);
//   }
// }
