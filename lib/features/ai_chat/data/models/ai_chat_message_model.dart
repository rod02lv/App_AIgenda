// lib/features/ai_chat/data/models/ai_chat_message_model.dart
//
// Local UI model — one bubble in the conversation. Not parsed from the
// API directly; the Cubit builds these from AiChatResponseModel /
// AiWelcomeModel and from what the user typed.

enum AiMessageSender { user, ai }

class AiChatMessageModel {
  final String text;
  final AiMessageSender sender;
  final DateTime timestamp;
  final bool isError; // true if this bubble is showing an error message

  const AiChatMessageModel({
    required this.text,
    required this.sender,
    required this.timestamp,
    this.isError = false,
  });
}
