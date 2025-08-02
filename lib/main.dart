import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

const List<Map<String, dynamic>> kIceServers = [
  {'urls': 'stun:stun.l.google.com:19302'},
];

const String kSignalingServerUrl = 'http://{SERVER_IP}:3000'; // IP local
const String kPredefinedId = '5551111111'; // ID de este dispositivo móvil

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final IO.Socket _socket;
  RTCPeerConnection? _peerConnection;
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  MediaStream? _localStream;

  @override
  void initState() {
    super.initState();
    _initializeRenderers();
    _connectSocket();
  }

  @override
  void dispose() {
    _socket.dispose();
    _remoteRenderer.dispose();
    _localRenderer.dispose();
    _peerConnection?.close();
    super.dispose();
  }

  Future<void> _initializeRenderers() async {
    await _localRenderer.initialize();
    await _remoteRenderer.initialize();
    await _openUserMedia();
  }

  Future<void> _openUserMedia() async {
    final stream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': true,
    });

    setState(() {
      _localStream = stream;
      _localRenderer.srcObject = stream;
      debugPrint('Cámara local iniciada');
    });
  }

  void _connectSocket() {
    _socket = IO.io(kSignalingServerUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    _socket.connect();

    _socket.on('connect', (_) {
      debugPrint('Socket conectado');
      _socket.emit('join', kPredefinedId);
    });

    _socket.on('offer', (data) async {
      debugPrint('Recibida oferta');
      final offer = RTCSessionDescription(data['sdp'], data['type']);
      await _handleOffer(offer);
    });

    _socket.on('ice-candidate', (data) async {
      debugPrint('Recibido ICE candidate');
      final candidate = RTCIceCandidate(
        data['candidate'],
        data['sdpMid'],
        data['sdpMLineIndex'],
      );
      await _peerConnection?.addCandidate(candidate);
    });
  }

  Future<void> _handleOffer(RTCSessionDescription offer) async {
    _peerConnection ??= await createPeerConnection({
      'iceServers': kIceServers,
    });

    _localStream?.getTracks().forEach((track) {
      _peerConnection!.addTrack(track, _localStream!);
    });

    _peerConnection!.onTrack = (event) {
      debugPrint('Track remoto recibido: ${event.track.kind}');
      if (event.streams.isNotEmpty) {
        setState(() {
          _remoteRenderer.srcObject = event.streams[0];
          debugPrint('Renderer remoto actualizado');
        });
      }
    };

    _peerConnection!.onIceCandidate = (candidate) {
      if (candidate != null) {
        debugPrint('Enviando ICE candidate');
        _socket.emit('ice-candidate', candidate.toMap());
      }
    };

    await _peerConnection!.setRemoteDescription(offer);
    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);
    _socket.emit('answer', {
      'type': answer.type,
      'sdp': answer.sdp,
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WebRTC Mobile Client',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('WebRTC Mobile Client'),
        ),
        body: Column(
          children: [
            Expanded(
              child: _remoteRenderer.srcObject != null
                  ? RTCVideoView(_remoteRenderer)
                  : const Center(child: Text('Esperando conexión remota...')),
            ),
            Expanded(
              child: _localRenderer.srcObject != null
                  ? RTCVideoView(_localRenderer, mirror: true)
                  : const Center(child: Text('Cámara local no iniciada')),
            ),
          ],
        ),
      ),
    );
  }
}
