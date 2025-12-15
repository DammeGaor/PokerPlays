import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class FerService {
  // Singleton pattern
  static final FerService _instance = FerService._internal();
  factory FerService() => _instance;
  FerService._internal();

  WebSocketChannel? _channel;
  
  // Broadcast stream controller so multiple listeners (pages) can hear the results
  final _emotionController = StreamController<dynamic>.broadcast();
  Stream<dynamic> get emotionStream => _emotionController.stream;

  bool get isConnected => _channel != null;

  /// Connects to the WebSocket if not already connected
  void connect() {
    if (_channel != null) return;

    try {
      // NOTE: For Android Emulator use 'ws://10.0.2.2:8080/ws'
      // For Real Device use your PC's IP e.g. 'ws://192.168.1.5:8080/ws'
      _channel = WebSocketChannel.connect(Uri.parse('ws://localhost:8080/ws'));
      print("FER Service: Connecting to WebSocket...");

      _channel!.stream.listen(
        (message) {
          try {
            final response = jsonDecode(message);
            _emotionController.add(response);
          } catch (e) {
            print("FER Service Error decoding JSON: $e");
          }
        },
        onError: (error) {
          print("FER Service WebSocket Error: $error");
          disconnect();
        },
        onDone: () {
          print("FER Service WebSocket Closed");
          disconnect();
        },
      );
    } catch (e) {
      print("FER Service Connection Failed: $e");
      disconnect();
    }
  }

  /// Sends a Base64 encoded image frame to the backend
  void sendFrame(String base64Frame) {
    if (_channel != null) {
      try {
        _channel!.sink.add(jsonEncode({
          'type': 'frame',
          'data': base64Frame,
        }));
      } catch (e) {
        print("FER Service Send Error: $e");
      }
    }
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }
  
  // Clean up controller when app terminates
  void dispose() {
    _emotionController.close();
    disconnect();
  }
}