// lib/Web_Socket/WebRTCClient.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:hive/hive.dart';
import 'package:logger/logger.dart';
import '../Shared_Configs/shared_config.dart';
import '../web_Socket/web_socket.dart' show HydraSocketClient;


/// Client WebRTC "haute-niveau" :
/// - crée et pilote le RTCPeerConnection
/// - génère et consomme SDP (offer/answer)
/// - gère trickle ICE (+ buffer)
/// - parle au backend via HydraSocketClient (WebSocket)


class WebRTCClient {
  RTCPeerConnection? _pc;
  MediaStream? localStream;
  MediaStream? remoteStream;

  // Getter public
  RTCPeerConnection? get pc => _pc;

  Future<void> init({bool video = false, List<Map<String, dynamic>>? iceServers}) async {
    final config = {
      'iceServers': iceServers ??
          [
            {'urls': 'stun:192.168.1.107:3478'},
            {
              'urls': 'turn:192.168.1.107:3478?transport=udp',
              'username': 'webrtc',
              'credential': 'supersecret',
            },
          ],
      'sdpSemantics': 'unified-plan',
    };

    _pc = await createPeerConnection(config, {});
    remoteStream = await createLocalMediaStream('remote');

    _pc!.onTrack = (RTCTrackEvent e) {
      for (final t in e.streams.first.getTracks()) {
        remoteStream!.addTrack(t);
      }
    };

    _pc!.onIceCandidate = (RTCIceCandidate c) {
      // => à envoyer via votre signalisation
      // signaling.send({'action':'ice_candidate', 'candidate': c.candidate, 'sdpMid': c.sdpMid, 'sdpMLineIndex': c.sdpMLineIndex});
    };

    // Obtenir le micro/caméra
    final constraints = {
      'audio': true,
      'video': video
          ? {
        'facingMode': 'user',
      }
          : false,
    };
    localStream = await navigator.mediaDevices.getUserMedia(constraints);

    // unified-plan : on ajoute des tracks
    for (var track in localStream!.getTracks()) {
      await _pc!.addTrack(track, localStream!);
    }
  }

  Future<void> dispose({bool notifyServer = false}) async {
    await _pc?.close();
    await localStream?.dispose();
    await remoteStream?.dispose();
    _pc = null;
  }

  Future<void> createOffer({
    required String recipient,
    required String callType,
    required Future<void> Function(Map<String, dynamic>) send, // fonction pour envoyer via WS
  }) async {
    final offer = await _pc!.createOffer({
      'offerToReceiveAudio': true,
      'offerToReceiveVideo': callType == 'video',
    });
    await _pc!.setLocalDescription(offer);

    await send({
      'action': 'call_offer',
      'recipient': recipient,
      'call_type': callType,
      'sdp': jsonEncode({
        'type': offer.type,
        'sdp': offer.sdp,
      }),
    });
  }

  Future<void> receiveCall({
    required String sdp,
    required String sender,
    required String callType,
    required Future<void> Function(Map<String, dynamic>) send,
  }) async {
    final remote = jsonDecode(sdp) as Map<String, dynamic>;
    final remoteDesc = RTCSessionDescription(remote['sdp'] as String, remote['type'] as String);

    await _pc!.setRemoteDescription(remoteDesc);

    final answer = await _pc!.createAnswer({
      'offerToReceiveAudio': true,
      'offerToReceiveVideo': callType == 'video',
    });
    await _pc!.setLocalDescription(answer);

    await send({
      'action': 'call_answer',
      'recipient': sender,
      'call_type': callType,
      'sdp': jsonEncode({
        'type': answer.type,
        'sdp': answer.sdp,
      }),
    });
  }

  // 🔁 Côté “callee” ou “caller” : appliquer les ICE du pair
  Future<void> handleRemoteCandidate(Map<String, dynamic> data) async {
    final cand = RTCIceCandidate(
      data['candidate'] as String?,
      data['sdpMid'] as String?,
      data['sdpMLineIndex'] as int?,
    );
    await _pc!.addCandidate(cand); // <= ✅ le bon nom
  }

  // Exemples d’aides
  Future<RTCSessionDescription?> get remoteDescription async => _pc?.getRemoteDescription();
  Future<RTCSessionDescription?> get localDescription async => _pc?.getLocalDescription();
}

