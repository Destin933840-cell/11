class ChatMessage {
  final String original;
  final String translated;
  final bool isMe;

  const ChatMessage({
    required this.original,
    required this.translated,
    required this.isMe,
  });

  factory ChatMessage.fromServer(Map<String, dynamic> data, String myUserId) {
    final senderId = data['senderId']?.toString() ?? '';
    return ChatMessage(
      original: data['original']?.toString() ?? '',
      translated: data['translated']?.toString() ?? '',
      isMe: senderId == myUserId,
    );
  }
}
