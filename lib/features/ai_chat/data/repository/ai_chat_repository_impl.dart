// lib/features/ai_chat/data/repository/ai_chat_repository_impl.dart

import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../domain/repositories/ai_chat_repository.dart';
import '../data_source/ai_chat_remote_data_source.dart';
import '../models/ai_chat_response_model.dart';
import '../models/ai_status_model.dart';
import '../models/ai_welcome_model.dart';

class AiChatRepositoryImpl implements AiChatRepository {
  final AiChatRemoteDataSource remote;
  AiChatRepositoryImpl(this.remote);

  static const int _maxPdfBytes = 10 * 1024 * 1024; // 10MB, per docs

  // Same _handleError philosophy as AuthRepositoryImpl /
  // AppConnectionsRepositoryImpl (problemDetails -> message -> fallback),
  // plus two extra cases: AiApiException (data source's success:false
  // envelope), and AI's nested {error:{code,message}} shape, which is
  // checked BEFORE the generic problemDetails fallback since that's the
  // documented shape for every AI endpoint's error responses.
  String _handleError(dynamic error) {
    if (error is AiApiException) {
      return error.message;
    }

    if (error is DioException) {
      if (error.response != null) {
        final data = error.response?.data;

        if (data is Map<String, dynamic>) {
          // AI endpoints' documented error shape: { success:false,
          // data:null, error:{code, message} }. Check this first —
          // otherwise the generic data['error']?.toString() fallback
          // below would print the raw map instead of the message.
          final aiError = data['error'];
          if (aiError is Map) {
            final msg = aiError['message']?.toString();
            if (msg != null && msg.isNotEmpty) return msg;
          }

          final problemDetails = data['problemDetails'];

          if (problemDetails is Map<String, dynamic>) {
            final errors = problemDetails['error'];

            if (errors is List && errors.isNotEmpty) {
              return errors.length >= 2
                  ? errors[1].toString()
                  : errors[0].toString();
            }
            return problemDetails['title'] ?? 'Server error occurred';
          }

          return data['message']?.toString() ?? 'Something went wrong';
        }

        // Parse-pdf docs specifically call out 504 for documents that
        // take too long to process server-side.
        if (error.response?.statusCode == 504) {
          return 'The document took too long to process. Try a smaller file.';
        }
        if (error.response?.statusCode == 500) {
          return 'Internal Server Error (500)';
        }
        if (error.response?.statusCode == 404) {
          return 'Service not found (404)';
        }
      }

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return 'The AI is taking longer than usual to respond. Please try again.';
      }

      if (error.type == DioExceptionType.connectionError) {
        return 'No internet connection. Please connect and try again.';
      }

      return 'Network error: ${error.type.name}';
    }

    return 'Unexpected error. Please try again.';
  }

  @override
  Future<Either<String, AiChatResponseModel>> sendMessage({
    required String message,
    String language = 'en',
  }) async {
    try {
      final result = await remote.sendMessage(message: message, language: language);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<String, AiStatusModel>> getStatus() async {
    try {
      final result = await remote.getStatus();
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<String, AiWelcomeModel>> getWelcome() async {
    try {
      final result = await remote.getWelcome();
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Stream<String> streamMessage({
    required String message,
    String language = 'en',
  }) async* {
    // Streams don't fit Either well (errors can happen mid-stream, after
    // tokens already went out) — translate to a friendly message and
    // rethrow instead, so the Cubit can catch it in its await-for's
    // try/catch same as any other stream error.
    try {
      yield* remote.streamMessage(message: message, language: language);
    } catch (e) {
      throw AiApiException(_handleError(e));
    }
  }

  @override
  Future<Either<String, String>> parsePdfDocument(File pdfFile) async {
    // Fail fast client-side per the documented guardrails, instead of
    // making a round trip the server will just reject anyway.
    if (!pdfFile.path.toLowerCase().endsWith('.pdf')) {
      return const Left('Only PDF files are supported.');
    }

    final sizeBytes = await pdfFile.length();
    if (sizeBytes > _maxPdfBytes) {
      return const Left('File exceeds the maximum allowed size of 10MB.');
    }
    if (sizeBytes == 0) {
      return const Left('This file is empty.');
    }

    try {
      final text = await remote.parsePdfDocument(pdfFile);
      return Right(text);
    } catch (e) {
      return Left(_handleError(e));
    }
  }
}
