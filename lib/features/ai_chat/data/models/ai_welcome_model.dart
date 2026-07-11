// lib/features/ai_chat/data/models/ai_welcome_model.dart

import '../../../../core/network/api_keys.dart';

class AiWelcomeModel {
  final String message;

  const AiWelcomeModel({required this.message});

  /// ⚠️ STUB endpoint per the AI docs: the backend currently always
  /// returns a static greeting and does not read real schedule/DB data
  /// yet. Still safe to call and display — just don't treat the content
  /// as personalized or live.
  factory AiWelcomeModel.fromJson(Map<String, dynamic> json) {
    return AiWelcomeModel(message: json[ApiKeys.aiChatMessage]?.toString() ?? '');
  }
}
