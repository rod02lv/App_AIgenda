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

  /// UI-only — shown as a small "📎 filename" chip on the bubble when a
  /// PDF was attached to this message. NOT sent to the backend; the
  /// extracted PDF text gets folded into `text` before sending instead.
  final String? attachedFileName;

  const AiChatMessageModel({
    required this.text,
    required this.sender,
    required this.timestamp,
    this.isError = false,
    this.attachedFileName,
  });

  Map<String, dynamic> toJson() => {
        'text': text,
        'sender': sender.name,
        'timestamp': timestamp.toIso8601String(),
        'isError': isError,
        'attachedFileName': attachedFileName,
      };

  factory AiChatMessageModel.fromJson(Map<String, dynamic> json) {
    return AiChatMessageModel(
      text: json['text'] as String? ?? '',
      sender: json['sender'] == 'user' ? AiMessageSender.user : AiMessageSender.ai,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      isError: json['isError'] as bool? ?? false,
      attachedFileName: json['attachedFileName'] as String?,
    );
  }
}
