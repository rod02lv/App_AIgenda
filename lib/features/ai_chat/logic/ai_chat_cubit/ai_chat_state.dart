// lib/features/ai_chat/logic/ai_chat_cubit/ai_chat_state.dart

import 'dart:io';

import '../../data/models/ai_chat_message_model.dart';

abstract class AiChatState {}

class AiChatInitial extends AiChatState {}

/// Fetching the welcome message when the screen first opens.
class AiChatWelcomeLoading extends AiChatState {}

/// Normal state: a conversation is up and running.
class AiChatReady extends AiChatState {
  /// Local id used to save/overwrite this conversation in chat history.
  final String sessionId;
  final List<AiChatMessageModel> messages;
  final bool isSending; // true while waiting for the AI's reply (or parsing an attachment)

  /// A PDF the user picked but hasn't sent yet — shown as a small chip
  /// above the input bar. Only uploaded/parsed when they hit Send, so
  /// they can type a question to go along with it first.
  final File? pendingAttachment;

  AiChatReady(
    this.messages, {
    required this.sessionId,
    this.isSending = false,
    this.pendingAttachment,
  });
}

/// The initial welcome fetch failed — screen can still show a retry
/// button or fall back to an empty conversation.
class AiChatWelcomeFailed extends AiChatState {
  final String message;
  AiChatWelcomeFailed(this.message);
}
