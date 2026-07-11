// lib/features/ai_chat/data/data_source/ai_chat_remote_data_source.dart

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_keys.dart';
import '../../../../core/network/api_service.dart';
import '../models/ai_chat_response_model.dart';
import '../models/ai_status_model.dart';
import '../models/ai_welcome_model.dart';

/// Thrown when the backend responds HTTP 200 but with `success: false`
/// inside the body. Carries the message straight from `error.message` so
/// the repository doesn't need to know about the envelope shape at all.
class AiApiException implements Exception {
  final String message;
  const AiApiException(this.message);

  @override
  String toString() => message;
}

class AiChatRemoteDataSource {
  final ApiService apiService;
  AiChatRemoteDataSource(this.apiService);

  /// Every AI endpoint wraps its payload in the same outer envelope:
  ///   { "success": bool, "data": {...} | null, "error": {"code","message"} | null }
  /// We intentionally only read `error.message` here (same convention as
  /// AuthRepositoryImpl / AppConnectionsRepositoryImpl — no code-based
  /// branching anywhere in the app). `error.code` (e.g. "UNAUTHORIZED")
  /// is ignored on purpose; the auth_interceptor already handles token
  /// refresh off the HTTP status code, not this string.
  Map<String, dynamic> _unwrap(dynamic raw) {
    final envelope = raw as Map<String, dynamic>;
    final success = envelope[ApiKeys.success] == true;
    if (!success) {
      final err = envelope[ApiKeys.error] as Map<String, dynamic>?;
      throw AiApiException(
        err?[ApiKeys.message]?.toString() ?? 'AI service returned an error',
      );
    }
    return (envelope[ApiKeys.data] as Map<String, dynamic>?) ?? {};
  }

  /// POST /api/ai/chat
  /// ✅ WORKING — plain text chat only (Gemini, `only-chat-gemini` mode).
  /// `tasks` / `notes` / `workspaces` / `tool_events` in the response
  /// always come back empty right now — Agent Actions & Agent Complex
  /// aren't wired up on the backend yet (see docs). Don't build UI that
  /// expects them to be populated yet.
  ///
  /// ⚠️ TIMEOUT: DioClient's global receiveTimeout is 20s, tuned for
  /// normal CRUD calls. A Gemini generation can legitimately take
  /// longer than that (cold starts especially), so this overrides the
  /// timeout for this call only — everything else in the app keeps the
  /// 20s default. Bump the duration further if you still see timeouts.
  Future<AiChatResponseModel> sendMessage({
    required String message,
    String language = 'en',
  }) async {
    final raw = await apiService.post(
      ApiEndpoints.aiChat,
      data: {
        ApiKeys.aiChatMessage: message,
        ApiKeys.aiChatLanguage: language,
      },
      options: Options(
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    return AiChatResponseModel.fromJson(_unwrap(raw));
  }

  /// GET /api/ai/status
  /// ✅ WORKING — confirms the AI server + router are reachable.
  Future<AiStatusModel> getStatus() async {
    final raw = await apiService.get(ApiEndpoints.aiStatus);
    return AiStatusModel.fromJson(_unwrap(raw));
  }

  /// GET /api/ai/welcome
  /// ⚠️ STUB — backend always returns a static greeting, doesn't read
  /// real schedule/DB data yet. Safe to call and display as-is.
  Future<AiWelcomeModel> getWelcome() async {
    final raw = await apiService.get(ApiEndpoints.aiWelcome);
    return AiWelcomeModel.fromJson(_unwrap(raw));
  }
}
