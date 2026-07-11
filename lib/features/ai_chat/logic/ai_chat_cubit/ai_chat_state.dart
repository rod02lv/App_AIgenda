// lib/features/ai_chat/logic/ai_chat_cubit/ai_chat_state.dart

import '../../data/models/ai_chat_message_model.dart';

abstract class AiChatState {}

class AiChatInitial extends AiChatState {}

/// Fetching the welcome message when the screen first opens.
class AiChatWelcomeLoading extends AiChatState {}

/// Normal state: a conversation is up and running.
class AiChatReady extends AiChatState {
  final List<AiChatMessageModel> messages;
  final bool isSending; // true while waiting for the AI's reply
  final String? welcomeMessage;
  
  AiChatReady(
    this.messages, {
    this.isSending = false,
    this.welcomeMessage,
  });
}

/// The initial welcome fetch failed — screen can still show a retry
/// button or fall back to an empty conversation.
class AiChatWelcomeFailed extends AiChatState {
  final String message;
  AiChatWelcomeFailed(this.message);
}
