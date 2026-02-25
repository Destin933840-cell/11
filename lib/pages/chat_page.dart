import 'dart:async';

import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../services/ws_service.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _inputController = TextEditingController();
  final _messages = <ChatMessage>[];

  final String _roomId = 'room1';
  final String _myUserId = 'me';
  final String _fromLang = 'zh';
  final String _toLang = 'th';

  late final WSService _wsService;
  StreamSubscription<Map<String, dynamic>>? _messageSub;
  StreamSubscription<bool>? _statusSub;

  bool _connected = false;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _wsService = WSService(serverUrl: 'ws://YOUR_SERVER_IP:3001');
    _connect();
  }

  void _connect() {
    _wsService.connect();

    _messageSub = _wsService.messages.listen((data) {
      if (data['type'] != 'message') return;
      setState(() {
        _messages.add(ChatMessage.fromServer(data, _myUserId));
      });
    });

    _statusSub = _wsService.connectionStatus.listen((isConnected) {
      setState(() {
        _connected = isConnected;
      });
    });
  }

  void _send() {
    final text = _inputController.text.trim();
    if (text.isEmpty || !_connected || _sending) return;

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      _wsService.send(
        roomId: _roomId,
        userId: _myUserId,
        fromLang: _fromLang,
        toLang: _toLang,
        text: text,
      );
      _inputController.clear();
    } catch (_) {
      setState(() {
        _error = '訊息傳送失敗，請稍後再試。';
      });
    } finally {
      setState(() {
        _sending = false;
      });
    }
  }

  @override
  void dispose() {
    _messageSub?.cancel();
    _statusSub?.cancel();
    _inputController.dispose();
    _wsService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Realtime Bilingual Chat'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Text(
                _connected ? 'Connected' : 'Disconnected',
                style: TextStyle(
                  color: _connected ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_error != null)
            Container(
              width: double.infinity,
              color: Colors.red.shade50,
              padding: const EdgeInsets.all(8),
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment:
                      msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 320),
                    decoration: BoxDecoration(
                      color: msg.isMe ? Colors.blue.shade50 : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(msg.original),
                        const SizedBox(height: 6),
                        Text(
                          msg.translated,
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      enabled: _connected,
                      decoration: const InputDecoration(
                        hintText: '輸入訊息…',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _connected && !_sending ? _send : null,
                    child: _sending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('送出'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
