import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

class WSService {
  WSService({required this.serverUrl});

  final String serverUrl;
  WebSocketChannel? _channel;

  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  final _statusController = StreamController<bool>.broadcast();

  Stream<Map<String, dynamic>> get messages => _messageController.stream;
  Stream<bool> get connectionStatus => _statusController.stream;

  bool get isConnected => _channel != null;

  void connect() {
    if (_channel != null) return;

    _channel = WebSocketChannel.connect(Uri.parse(serverUrl));
    _statusController.add(true);

    _channel!.stream.listen(
      (event) {
        try {
          final decoded = jsonDecode(event.toString()) as Map<String, dynamic>;
          _messageController.add(decoded);
        } catch (_) {
          // Ignore malformed payloads.
        }
      },
      onError: (_) => _handleDisconnect(),
      onDone: _handleDisconnect,
    );
  }

  void send({
    required String roomId,
    required String userId,
    required String fromLang,
    required String toLang,
    required String text,
  }) {
    final payload = {
      'type': 'message',
      'roomId': roomId,
      'userId': userId,
      'fromLang': fromLang,
      'toLang': toLang,
      'text': text,
    };

    _channel?.sink.add(jsonEncode(payload));
  }

  void _handleDisconnect() {
    _channel = null;
    _statusController.add(false);
  }

  Future<void> dispose() async {
    await _channel?.sink.close();
    _channel = null;
    await _messageController.close();
    await _statusController.close();
  }
}
