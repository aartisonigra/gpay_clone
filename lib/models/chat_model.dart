// lib/models/chat_model.dart
class ChatMessage {
  final String text;
  final bool isMe;
  final String time;

  ChatMessage({
    required this.text,
    required this.isMe,
    this.time = "10:30 AM", // Default time
  });
}
