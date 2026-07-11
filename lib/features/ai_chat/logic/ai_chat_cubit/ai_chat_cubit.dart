// lib/features/ai_chat/logic/ai_chat_cubit/ai_chat_cubit.dart

import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/ai_chat_message_model.dart';
import '../../data/models/ai_chat_response_model.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import 'ai_chat_state.dart';

class AiChatCubit extends Cubit<AiChatState> {
  final AiChatRepository repo;
  AiChatCubit(this.repo) : super(AiChatInitial());

  List<AiChatMessageModel> _currentMessagesOrEmpty() {
    final s = state;
    if (s is AiChatReady) return s.messages;
    return const [];
  }

  /// Call once when the screen opens. Fetches the (currently static —
  /// see AiWelcomeModel) welcome message and seeds the conversation with
  /// it as the first AI bubble.
  Future<void> loadWelcome() async {
    emit(AiChatWelcomeLoading());
    final result = await repo.getWelcome();
    result.fold(
      (err) => emit(AiChatWelcomeFailed(err)),
      (welcome) => emit(
        AiChatReady([
          AiChatMessageModel(
            text: welcome.message,
            sender: AiMessageSender.ai,
            timestamp: DateTime.now(),
          ),
        ]),
      ),
    );
  }

  /// Starts an empty conversation without calling /welcome — useful as
  /// a fallback if loadWelcome() fails and the user wants to just type.
  void startEmptyConversation() => emit(AiChatReady(const []));

  /// The backend's canned response when a message gets routed to the
  /// not-yet-wired-up Agent Complex/Actions path (see AI docs). Matched
  /// so the chat can show something more useful than the raw stub text.
  static const _agentStubMessage = "I couldn't generate a response.";

  bool _isAgentStub(AiChatResponseModel response) =>
      response.model.contains('complex') ||
      response.model.contains('agent') ||
      response.message.trim() == _agentStubMessage;

  /// Sends a user message to POST /api/ai/chat and appends both the
  /// user bubble and the AI's reply to the conversation.
  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final current = _currentMessagesOrEmpty();
    final userMessage = AiChatMessageModel(
      text: trimmed,
      sender: AiMessageSender.user,
      timestamp: DateTime.now(),
    );

    emit(AiChatReady([...current, userMessage], isSending: true));

    final result = await repo.sendMessage(message: trimmed);

    result.fold(
      (err) => emit(
        AiChatReady(
          [
            ...current,
            userMessage,
            AiChatMessageModel(
              text: err,
              sender: AiMessageSender.ai,
              timestamp: DateTime.now(),
              isError: true,
            ),
          ],
          isSending: false,
        ),
      ),
      (response) {
        // ⚠️ As of testing on 2026-07-11, the backend appears to ALWAYS
        // route to gemini-adk-complex-structured and return this fixed
        // stub, regardless of message content — not just for "planning"
        // style requests as the AI docs originally described. This is a
        // backend/AI-service issue, not something fixable from Flutter:
        // the request reaches the server, gets a 200, and this is
        // literally what it sends back. Flag this to the backend/AI
        // team — until it's fixed, no message will get a real reply.
        final replyText = _isAgentStub(response)
            ? "The AI assistant isn't generating a response right now — this looks like a backend issue, not something wrong with what you typed. It's been flagged to the team."
            : response.message;

        emit(
          AiChatReady(
            [
              ...current,
              userMessage,
              AiChatMessageModel(
                text: replyText,
                sender: AiMessageSender.ai,
                timestamp: DateTime.now(),
              ),
            ],
            isSending: false,
          ),
        );
      },
    );
  }

  /// Same as sendMessage() but uses the token-by-token streaming
  /// endpoint (/api/ai/chat/stream) for a live "typing" effect — the AI
  /// bubble grows as tokens arrive instead of appearing all at once.
  /// Untested against the live backend so far; may hit the same
  /// misrouting issue documented on sendMessage() above.
  Future<void> sendMessageStreaming(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final current = _currentMessagesOrEmpty();
    final userMessage = AiChatMessageModel(
      text: trimmed,
      sender: AiMessageSender.user,
      timestamp: DateTime.now(),
    );
    final aiTimestamp = DateTime.now();
    final buffer = StringBuffer();

    // Seed an empty AI bubble right away so the UI has something to
    // show (e.g. a typing indicator) while the first token is in flight.
    emit(
      AiChatReady(
        [
          ...current,
          userMessage,
          AiChatMessageModel(text: '', sender: AiMessageSender.ai, timestamp: aiTimestamp),
        ],
        isSending: true,
      ),
    );

    try {
      await for (final token in repo.streamMessage(message: trimmed)) {
        buffer.write(buffer.isEmpty ? token : ' $token');
        emit(
          AiChatReady(
            [
              ...current,
              userMessage,
              AiChatMessageModel(text: buffer.toString(), sender: AiMessageSender.ai, timestamp: aiTimestamp),
            ],
            isSending: true,
          ),
        );
      }

      emit(
        AiChatReady(
          [
            ...current,
            userMessage,
            AiChatMessageModel(text: buffer.toString(), sender: AiMessageSender.ai, timestamp: aiTimestamp),
          ],
          isSending: false,
        ),
      );
    } catch (e) {
      // The repository already translates errors into a friendly
      // message before rethrowing (same contract as the Either-based
      // methods) — e.toString() is safe to show directly here.
      emit(
        AiChatReady(
          [
            ...current,
            userMessage,
            AiChatMessageModel(
              text: e.toString(),
              sender: AiMessageSender.ai,
              timestamp: DateTime.now(),
              isError: true,
            ),
          ],
          isSending: false,
        ),
      );
    }
  }

  /// Uploads [pdfFile] to /api/ai/parse-pdf and appends a small
  /// confirmation bubble on success. Returns the raw extracted text so
  /// the caller (e.g. the input bar's attach button) can decide what to
  /// do with it next — pre-fill the input, send it as the next message,
  /// etc. Returns null on failure (the error is already shown as a
  /// bubble, same as sendMessage()'s error path).
  Future<String?> attachAndParsePdf(File pdfFile) async {
    final current = _currentMessagesOrEmpty();
    final fileName = pdfFile.path.split(Platform.pathSeparator).last;

    emit(AiChatReady(current, isSending: true));

    final result = await repo.parsePdfDocument(pdfFile);

    return result.fold(
      (err) {
        emit(
          AiChatReady(
            [
              ...current,
              AiChatMessageModel(
                text: 'Couldn\'t read "$fileName": $err',
                sender: AiMessageSender.ai,
                timestamp: DateTime.now(),
                isError: true,
              ),
            ],
            isSending: false,
          ),
        );
        return null;
      },
      (text) {
        emit(
          AiChatReady(
            [
              ...current,
              AiChatMessageModel(
                text: 'Extracted text from "$fileName" — ready to ask about it.',
                sender: AiMessageSender.ai,
                timestamp: DateTime.now(),
              ),
            ],
            isSending: false,
          ),
        );
        return text;
      },
    );
  }
}
