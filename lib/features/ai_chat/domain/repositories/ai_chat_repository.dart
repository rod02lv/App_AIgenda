// lib/features/ai_chat/domain/repositories/ai_chat_repository.dart

import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../data/models/ai_chat_response_model.dart';
import '../../data/models/ai_status_model.dart';
import '../../data/models/ai_welcome_model.dart';

/// Abstract contract for AI Chat data operations.
/// Implemented by [AiChatRepositoryImpl] in the data layer.
abstract class AiChatRepository {
  /// POST /api/ai/chat — text-only. ⚠️ As of 2026-07-11 testing, the
  /// backend is misrouting every message to the not-yet-wired-up Agent
  /// Complex path and returning a fixed stub reply, regardless of
  /// content — flagged to the backend team. Kept here since it should
  /// start working the moment that's fixed; nothing to change on the
  /// Flutter side.
  Future<Either<String, AiChatResponseModel>> sendMessage({
    required String message,
    String language,
  });

  /// GET /api/ai/status — ✅ working.
  Future<Either<String, AiStatusModel>> getStatus();

  /// GET /api/ai/welcome — ⚠️ stub on the backend (static response).
  Future<Either<String, AiWelcomeModel>> getWelcome();

  /// POST /api/ai/chat/stream — token-by-token SSE stream. Untested
  /// against the live backend so far; may or may not hit the same
  /// misrouting issue as sendMessage() above.
  Stream<String> streamMessage({
    required String message,
    String language,
  });

  /// POST /api/ai/parse-pdf — uploads a PDF, returns its extracted text.
  /// Validates size (max 10MB) and extension (.pdf) client-side before
  /// making the request, per the documented server-side guardrails.
  Future<Either<String, String>> parsePdfDocument(File pdfFile);
}
