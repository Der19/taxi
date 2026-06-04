import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:logger/logger.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../Shared_Configs/shared_config.dart';

class HydraSocketClient {
  static HydraSocketClient? _instance; // Singleton instance
  static final Logger logger = Logger();

  IOWebSocketChannel? _client;
  bool _isConnected = false;
  final Queue<String> _sendBuffer = Queue<String>();
  final StreamController<dynamic> _dataController = StreamController<dynamic>.broadcast();
  final StreamController<bool> _connectionStatusController = StreamController<bool>.broadcast();

  Timer? _heartbeatTimer;
  int _retryCount = 0;

  final int _heartbeatInterval = 10; // in seconds
  final int _maxRetries = 5;

  // Private constructor
  HydraSocketClient._internal();

  // Singleton accessor
  static HydraSocketClient getInstance() {
    _instance ??= HydraSocketClient._internal();
    return _instance!;
  }

  Stream<dynamic> get onDataReceived => _dataController.stream;
  Stream<bool> get connectionStatus => _connectionStatusController.stream;

  bool get isConnected => _isConnected;

  Future<void> connectToSocket() async {
    if (_isConnected) return;

    final accountNumber = Hive.box("account_data").get("account_number");
    if (accountNumber == null) {
      logger.e("Account number is missing!");
      return;
    }

    final String endpoint = SharedConfig.getWebSocketUrl(accountNumber);
    logger.d("Connecting to WebSocket at $endpoint");

    try {
      _client = IOWebSocketChannel.connect(endpoint);
      _isConnected = true;
      _retryCount = 0;

      logger.d("WebSocket connected.");
      _connectionStatusController.add(true);
      _startHeartbeat();
      _flushSendBuffer();
      _listenToMessages();
    } catch (e) {
      logger.e("Error connecting to WebSocket: $e");
      _connectionStatusController.add(false);
      _attemptReconnect();
    }
  }

  void _listenToMessages() {
    _client?.stream.listen(
          (message) {
        logger.d("Raw message received: $message");
        try {
          final data = json.decode(message);

          // Filter messages by account number if necessary
          final accountNumber = Hive.box("account_data").get("account_number");
          if (data['accountNumber'] == accountNumber) {
            _dataController.add(data);

            // Vérifie si c'est un appel entrant
            if (data['action'] == 'incoming') {
              logger.d("📞 Appel entrant reçu de ${data['caller_first_name']} ${data['caller_last_name']} (${data['caller_id']})");
              _dataController.add(data); // On transmet aux listeners
              return;
            }

            // Sinon, on garde l'ancien comportement (messages liés au compte)
            final accountNumber = Hive.box("account_data").get("account_number");
            if (data['accountNumber'] == accountNumber) {
              _dataController.add(data);
            }else {
              logger.w("Ignored message for another account: ${data['accountNumber']}");
            }
          } else {
            logger.w("Ignored message for another account: ${data['accountNumber']}");
          }
        } catch (e) {
          logger.e("Error decoding message: $e");
        }
      },
      onDone: () {
        logger.w("WebSocket connection closed.");
        _attemptReconnect();
      },
      onError: (error) {
        logger.e("WebSocket error: $error");
        _attemptReconnect();
      },
    );
  }

  Function(Map<String, dynamic>)? onCallIncoming;

  void _attemptReconnect() {
    if (_retryCount >= _maxRetries) {
      logger.e("Maximum reconnection attempts reached.");
      disconnect();
      return;
    }

    _retryCount++;
    final delay = Duration(seconds: min(pow(2, _retryCount).toInt(), 30)); // Limit delay to 30 seconds
    logger.d("Reconnecting in ${delay.inSeconds} seconds...");

    Future.delayed(delay, connectToSocket);
  }

  void _startHeartbeat() {
    _heartbeatTimer = Timer.periodic(Duration(seconds: _heartbeatInterval), (timer) {
      if (_isConnected) {
        logger.d("Sending heartbeat");
        _client?.sink.add(SharedConfig.heartbeatEndpoint);
      }
    });
  }

  void _flushSendBuffer() {
    while (_sendBuffer.isNotEmpty) {
      final message = _sendBuffer.removeFirst();
      logger.d("Flushing buffered message: $message");
      _client?.sink.add(message);
    }
  }

  void sendMessage(String message) {
    if (_isConnected) {
      logger.d("Sending message: $message");
      _client?.sink.add(message);
    } else {
      logger.w("WebSocket not connected. Buffering message: $message");
      _sendBuffer.add(message);
    }
  }

  void disconnect() {
    logger.d("Disconnecting WebSocket.");
    _heartbeatTimer?.cancel();
    _client?.sink.close(status.goingAway);
    _client = null;
    _isConnected = false;
    _connectionStatusController.add(false);
  }

  void dispose() {
    logger.d("Disposing WebSocket client.");
    _heartbeatTimer?.cancel();
    _dataController.close();
    _connectionStatusController.close();
    _client?.sink.close(status.goingAway);
    _client = null;
    _isConnected = false;
  }
}
