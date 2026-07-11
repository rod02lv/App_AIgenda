// lib/features/ai_chat/data/data_source/ai_chat_remote_data_source.dart

import 'dart:convert';
import 'dart:io';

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
  final Dio dio;
  AiChatRemoteDataSource(this.apiService, this.dio);

  /// Every AI endpoint wraps its payload in the same outer envelope:
  ///   { "success": bool, "data": {...} | "string" | null, "error": {"code","message"} | null }
  /// We intentionally only read `error.message` here (same convention as
  /// AuthRepositoryImpl / AppConnectionsRepositoryImpl — no code-based
  /// branching anywhere in the app). `error.code` (e.g. "UNAUTHORIZED")
  /// is ignored on purpose; the auth_interceptor already handles token
  /// refresh off the HTTP status code, not this string.
  ///
  /// Returns whatever `data` is — most AI endpoints return an object,
  /// but parse-pdf returns a plain string, so this stays untyped and
  /// each caller casts to what it expects.
  dynamic _unwrapAny(dynamic raw) {
    final envelope = raw as Map<String, dynamic>;
    final success = envelope[ApiKeys.success] == true;
    if (!success) {
      final err = envelope[ApiKeys.error] as Map<String, dynamic>?;
      throw AiApiException(
        err?[ApiKeys.message]?.toString() ?? 'AI service returned an error',
      );
    }
    return envelope[ApiKeys.data];
  }

  /// Convenience wrapper for the (common) case where `data` is an object.
  Map<String, dynamic> _unwrap(dynamic raw) =>
      (_unwrapAny(raw) as Map<String, dynamic>?) ?? {};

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

  /// POST /api/ai/chat/stream
  /// Token-by-token SSE stream. Yields already-sanitized text chunks —
  /// the mandatory "data: " prefix and the blank keep-alive lines
  /// between events are stripped here, so the UI layer can just
  /// concatenate whatever this yields.
  ///
  /// Uses the raw injected [dio] instead of [apiService] because this is
  /// a fundamentally different kind of call (ResponseType.stream instead
  /// of decoded JSON). It still goes through the same interceptors
  /// (auth token injection, etc.) since it's the same underlying Dio
  /// instance [apiService] wraps internally.
  ///
  /// Error scenarios per docs: an expired/missing token gets rejected
  /// with 401 before the channel even opens — that surfaces as a normal
  /// DioException thrown by the `await dio.post(...)` line below, same
  /// as any other endpoint. If the caller cancels their subscription
  /// mid-stream, the server closes its side via CancellationToken —
  /// nothing extra to handle here, just don't forget to cancel your
  /// StreamSubscription when leaving the chat screen.
  Stream<String> streamMessage({
    required String message,
    String language = 'en',
  }) async* {
    final response = await dio.post<ResponseBody>(
      ApiEndpoints.aiChatStream,
      data: {
        ApiKeys.aiChatMessage: message,
        ApiKeys.aiChatLanguage: language,
      },
      options: Options(
        responseType: ResponseType.stream,
        headers: {
          'Accept': 'text/event-stream',
          'Cache-Control': 'no-cache',
        },
        // A long generation can legitimately keep this connection open
        // for a while — don't let the normal CRUD receive timeout cut
        // it off mid-stream.
        receiveTimeout: const Duration(minutes: 5),
      ),
    );

    final lines = response.data!.stream
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    await for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue; // blank line = SSE event separator
      if (!line.startsWith('data:')) continue;
      final token = line.substring(5).trimLeft();
      if (token.isEmpty) continue;
      yield token;
    }
  }

  /// POST /api/ai/parse-pdf
  /// Uploads a PDF (multipart/form-data, field name literally "file")
  /// and returns the raw extracted text. Server-side guardrails per
  /// docs: max 10MB, .pdf extension only (case-insensitive) — the
  /// repository validates both of these BEFORE calling this, to fail
  /// fast without a round trip; this method assumes the file already
  /// passed that check.
  Future<String> parsePdfDocument(File pdfFile) async {
    final fileName = pdfFile.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      ApiKeys.pdfFileField: await MultipartFile.fromFile(
        pdfFile.path,
        filename: fileName,
      ),
    });

    final raw = await apiService.post(
      ApiEndpoints.aiParsePdf,
      data: formData,
      options: Options(
        headers: {'Content-Type': 'multipart/form-data'},
        // Large/scanned PDFs can take a while to OCR/parse server-side —
        // docs explicitly document a 504 timeout scenario for this.
        sendTimeout: const Duration(minutes: 2),
        receiveTimeout: const Duration(minutes: 3),
      ),
    );

    return _unwrapAny(raw) as String? ?? '';
  }
}
