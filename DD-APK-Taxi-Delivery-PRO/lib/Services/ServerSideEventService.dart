// import 'package:rezilux.dd_transfer/Http_Request/server_side_event.dart';
// import 'package:rezilux.dd_transfer/Shared_Configs/shared_config.dart';

// class SSE {
//   static testSse() {
//     String endpoint = "ddbank/accouts/806324/";

//     var myStream = Sse.connect(
//       uri: Uri.parse(SharedConfig().BASE_URL + endpoint),
//       closeOnError: true,
//       withCredentials: false,
//     ).stream;

//     print(
//         "*****************************SSE IS STARTED AND LISTENING**********************");

//     myStream.listen(
//       (event) {
//         print('*******************Received: ' +
//             DateTime.now().millisecondsSinceEpoch.toString() +
//             ' : ' +
//             event.toString() +
//             "****************************");
//         // Handle the received event data here
//       },
//       onDone: () {
//         print(
//             '**************************SSE CONNECTION CLOSED OR LOST****************************.');
//       },
//       onError: (error) {
//         print('Error: $error');
//         // Handle the error, you might want to attempt to reconnect
//       },
//       cancelOnError: true,
//     );
//   }
// }
