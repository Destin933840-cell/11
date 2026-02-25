import 'package:flutter/material.dart';

import 'pages/chat_page.dart';

void main() {
  runApp(const TranslationChatApp());
}

class TranslationChatApp extends StatelessWidget {
  const TranslationChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Realtime Bilingual Chat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ChatPage(),
    );
  }
}
