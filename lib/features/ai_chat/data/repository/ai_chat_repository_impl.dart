// lib/features/ai_chat/data/repository/ai_chat_repository_impl.dart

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

  // Same _handleError philosophy as AuthRepositoryImpl /
  // AppConnectionsRepositoryImpl (problemDetails -> message -> fallback),
  // plus one extra case: AiApiException, which the data source throws
  // when the envelope says success:false even on a 200 response.
  String _handleError(dynamic error) {
    if (error is AiApiException) {
      return error.message;
    }

    if (error is DioException) {
      if (error.response != null) {
        final data = error.response?.data;

        if (data is Map<String, dynamic>) {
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

          return data['message']?.toString() ??
              data['error']?.toString() ??
              'Something went wrong';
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
}
