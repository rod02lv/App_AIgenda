// lib/features/ai_chat/data/models/ai_chat_session_model.dart
//
// One saved conversation for the chat-history feature. Local-only for
// now — the AI docs don't expose a "list past conversations" endpoint.

import 'ai_chat_message_model.dart';

class AiChatSessionModel {
  final String id;
  final String title;
  final DateTime updatedAt;
  final List<AiChatMessageModel> messages;

  const AiChatSessionModel({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
  });

  /// Derives a short title from the first user message so the history
  /// list doesn't just show "Chat" for every entry.
  factory AiChatSessionModel.fromMessages({
    required String id,
    required List<AiChatMessageModel> messages,
  }) {
    AiChatMessageModel? firstUserMsg;
    for (final m in messages) {
      if (m.sender == AiMessageSender.user) {
        firstUserMsg = m;
        break;
      }
    }
    final raw = (firstUserMsg?.text ?? '').trim();
    final title = raw.length > 40 ? '${raw.substring(0, 40)}…' : raw;

    return AiChatSessionModel(
      id: id,
      title: title.isEmpty ? 'New chat' : title,
      updatedAt: DateTime.now(),
      messages: messages,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'updatedAt': updatedAt.toIso8601String(),
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory AiChatSessionModel.fromJson(Map<String, dynamic> json) {
    return AiChatSessionModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Chat',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      messages: (json['messages'] as List<dynamic>? ?? [])
          .map((e) => AiChatMessageModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
