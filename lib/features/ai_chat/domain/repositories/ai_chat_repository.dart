// lib/features/ai_chat/domain/repositories/ai_chat_repository.dart

import 'package:dartz/dartz.dart';

import '../../data/models/ai_chat_response_model.dart';
import '../../data/models/ai_status_model.dart';
import '../../data/models/ai_welcome_model.dart';

/// Abstract contract for AI Chat data operations.
/// Implemented by [AiChatRepositoryImpl] in the data layer.
abstract class AiChatRepository {
  /// POST /api/ai/chat — ✅ working, text-only.
  Future<Either<String, AiChatResponseModel>> sendMessage({
    required String message,
    String language,
  });

  /// GET /api/ai/status — ✅ working.
  Future<Either<String, AiStatusModel>> getStatus();

  /// GET /api/ai/welcome — ⚠️ stub on the backend (static response).
  Future<Either<String, AiWelcomeModel>> getWelcome();
}
