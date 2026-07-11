// lib/features/ai_chat/logic/ai_chat_cubit/ai_chat_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/ai_chat_message_model.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import 'ai_chat_state.dart';

class AiChatCubit extends Cubit<AiChatState> {
  final AiChatRepository repo;
  String? _welcomeMessage;
  
  AiChatCubit(this.repo) : super(AiChatInitial());

  List<AiChatMessageModel> _currentMessagesOrEmpty() {
    final s = state;
    if (s is AiChatReady) return s.messages;
    return const [];
  }
  
  String? _currentWelcomeMessage() {
    final s = state;
    if (s is AiChatReady) return s.welcomeMessage;
    return _welcomeMessage;
  }

  /// Call once when the screen opens. Fetches the (currently static —
  /// see AiWelcomeModel) welcome message and seeds the conversation with
  /// it as the first AI bubble.
  Future<void> loadWelcome() async {
    emit(AiChatWelcomeLoading());
    final result = await repo.getWelcome();
    result.fold(
      (err) => emit(AiChatWelcomeFailed(err)),
      (welcome) {
        _welcomeMessage = welcome.message;
        emit(
          AiChatReady(
            [
              AiChatMessageModel(
                text: welcome.message,
                sender: AiMessageSender.ai,
                timestamp: DateTime.now(),
              ),
            ],
            welcomeMessage: welcome.message,
          ),
        );
      },
    );
  }

  /// Starts an empty conversation without calling /welcome — useful as
  /// a fallback if loadWelcome() fails and the user wants to just type.
  void startEmptyConversation() => emit(AiChatReady(const [], welcomeMessage: _welcomeMessage));

  /// Sends a user message to POST /api/ai/chat and appends both the
  /// user bubble and the AI's reply to the conversation.
  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final current = _currentMessagesOrEmpty();
    final welcomeMsg = _currentWelcomeMessage();
    final userMessage = AiChatMessageModel(
      text: trimmed,
      sender: AiMessageSender.user,
      timestamp: DateTime.now(),
    );

    emit(AiChatReady([...current, userMessage], isSending: true, welcomeMessage: welcomeMsg));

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
          welcomeMessage: welcomeMsg,
        ),
      ),
      (response) => emit(
        AiChatReady(
          [
            ...current,
            userMessage,
            AiChatMessageModel(
              text: response.message,
              sender: AiMessageSender.ai,
              timestamp: DateTime.now(),
            ),
          ],
          isSending: false,
          welcomeMessage: welcomeMsg,
        ),
      ),
    );
  }
}
