// lib/features/ai_chat/logic/ai_chat_cubit/ai_chat_cubit.dart

import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/data_source/ai_chat_history_local_data_source.dart';
import '../../data/models/ai_chat_message_model.dart';
import '../../data/models/ai_chat_session_model.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import 'ai_chat_state.dart';

class AiChatCubit extends Cubit<AiChatState> {
  final AiChatRepository repo;
  final AiChatHistoryLocalDataSource historyDataSource;

  /// Identifies the conversation currently on screen, for saving/loading
  /// it in history. A fresh id is generated whenever a new chat starts
  /// (cubit construction, or startNewChat()/openSession()).
  String _sessionId = _newSessionId();

  AiChatCubit(this.repo, this.historyDataSource) : super(AiChatInitial());

  static String _newSessionId() => DateTime.now().microsecondsSinceEpoch.toString();

  List<AiChatMessageModel> _currentMessagesOrEmpty() {
    final s = state;
    if (s is AiChatReady) return s.messages;
    return const [];
  }

  File? _currentPendingAttachment() {
    final s = state;
    if (s is AiChatReady) return s.pendingAttachment;
    return null;
  }

  Future<void> _persistSession(List<AiChatMessageModel> messages) async {
    if (messages.isEmpty) return;
    await historyDataSource.saveSession(
      AiChatSessionModel.fromMessages(id: _sessionId, messages: messages),
    );
  }

  // ── Starting / loading conversations ──────────────────────────

  /// Call once when the screen opens. Fetches the (currently static —
  /// see AiWelcomeModel) welcome message and seeds the conversation with
  /// it as the first AI bubble.
  Future<void> loadWelcome() async {
    emit(AiChatWelcomeLoading());
    final result = await repo.getWelcome();
    result.fold(
      (err) => emit(AiChatWelcomeFailed(err)),
      (welcome) => emit(
        AiChatReady(
          [
            AiChatMessageModel(
              text: welcome.message,
              sender: AiMessageSender.ai,
              timestamp: DateTime.now(),
            ),
          ],
          sessionId: _sessionId,
        ),
      ),
    );
  }

  /// Starts an empty conversation without calling /welcome — useful as
  /// a fallback if loadWelcome() fails and the user wants to just type.
  void startEmptyConversation() => emit(AiChatReady(const [], sessionId: _sessionId));

  /// Abandons the current conversation (already saved to history as
  /// messages came in) and starts a brand new one.
  Future<void> startNewChat() async {
    _sessionId = _newSessionId();
    await loadWelcome();
  }

  /// Loads a previously saved conversation from history back onto the
  /// screen. Does nothing if [id] isn't found (e.g. it was deleted).
  Future<void> openSession(String id) async {
    final sessions = await historyDataSource.loadSessions();
    AiChatSessionModel? match;
    for (final s in sessions) {
      if (s.id == id) {
        match = s;
        break;
      }
    }
    if (match == null) return;
    _sessionId = id;
    emit(AiChatReady(match.messages, sessionId: id));
  }

  Future<List<AiChatSessionModel>> loadHistory() => historyDataSource.loadSessions();

  Future<void> deleteSession(String id) => historyDataSource.deleteSession(id);

  // ── Composing a message (with an optional pending PDF) ──────────

  /// Marks [file] as "attached, not sent yet" — shown as a chip above
  /// the input bar. It isn't uploaded/parsed until sendMessage() is
  /// called, so the user can type a question to go along with it first.
  void attachPdfPending(File file) {
    emit(
      AiChatReady(
        _currentMessagesOrEmpty(),
        sessionId: _sessionId,
        pendingAttachment: file,
      ),
    );
  }

  void removePendingAttachment() {
    emit(AiChatReady(_currentMessagesOrEmpty(), sessionId: _sessionId));
  }

  /// Sends [text] to POST /api/ai/chat. If a PDF is pending (see
  /// attachPdfPending()), it's parsed first and its extracted text is
  /// folded into the outgoing message as context — the user only ever
  /// sees what they typed plus a small "📎 filename" chip, never the
  /// raw extracted text, in their own bubble.
  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    final pending = _currentPendingAttachment();
    if (trimmed.isEmpty && pending == null) return;

    final current = _currentMessagesOrEmpty();
    final fileName = pending?.path.split(Platform.pathSeparator).last;

    final userMessage = AiChatMessageModel(
      text: trimmed.isEmpty ? 'Attached "$fileName"' : trimmed,
      sender: AiMessageSender.user,
      timestamp: DateTime.now(),
      attachedFileName: fileName,
    );

    final afterUser = [...current, userMessage];
    // Clears the pending chip immediately (pendingAttachment: null by
    // default) while the send is in flight.
    emit(AiChatReady(afterUser, sessionId: _sessionId, isSending: true));

    var outgoing = trimmed;

    if (pending != null) {
      final parsed = await repo.parsePdfDocument(pending);
      final failed = parsed.fold((_) => true, (_) => false);

      if (failed) {
        final err = parsed.fold((l) => l, (_) => 'Could not read the file.');
        final messages = [
          ...afterUser,
          AiChatMessageModel(
            text: 'Couldn\'t read "$fileName": $err',
            sender: AiMessageSender.ai,
            timestamp: DateTime.now(),
            isError: true,
          ),
        ];
        emit(AiChatReady(messages, sessionId: _sessionId, isSending: false));
        await _persistSession(messages);
        return;
      }

      final extracted = parsed.fold((_) => '', (r) => r);
      outgoing = trimmed.isEmpty
          ? 'Summarize this document:\n\n$extracted'
          : '$trimmed\n\n[Attached file: $fileName]\n$extracted';
    }

    final result = await repo.sendMessage(message: outgoing);

    final finalMessages = result.fold<List<AiChatMessageModel>>(
      (err) => [
        ...afterUser,
        AiChatMessageModel(text: err, sender: AiMessageSender.ai, timestamp: DateTime.now(), isError: true),
      ],
      (response) => [
        ...afterUser,
        AiChatMessageModel(text: response.message, sender: AiMessageSender.ai, timestamp: DateTime.now()),
      ],
    );

    emit(AiChatReady(finalMessages, sessionId: _sessionId, isSending: false));
    await _persistSession(finalMessages);
  }

  /// Same as sendMessage() but uses the token-by-token streaming
  /// endpoint (/api/ai/chat/stream) for a live "typing" effect. Doesn't
  /// currently support a pending PDF attachment — use sendMessage() for
  /// that until this is extended the same way.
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

    emit(
      AiChatReady(
        [...current, userMessage, AiChatMessageModel(text: '', sender: AiMessageSender.ai, timestamp: aiTimestamp)],
        sessionId: _sessionId,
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
            sessionId: _sessionId,
            isSending: true,
          ),
        );
      }

      final finalMessages = [
        ...current,
        userMessage,
        AiChatMessageModel(text: buffer.toString(), sender: AiMessageSender.ai, timestamp: aiTimestamp),
      ];
      emit(AiChatReady(finalMessages, sessionId: _sessionId, isSending: false));
      await _persistSession(finalMessages);
    } catch (e) {
      // The repository already translates errors into a friendly
      // message before rethrowing (same contract as the Either-based
      // methods) — e.toString() is safe to show directly here.
      final finalMessages = [
        ...current,
        userMessage,
        AiChatMessageModel(text: e.toString(), sender: AiMessageSender.ai, timestamp: DateTime.now(), isError: true),
      ];
      emit(AiChatReady(finalMessages, sessionId: _sessionId, isSending: false));
      await _persistSession(finalMessages);
    }
  }
}
