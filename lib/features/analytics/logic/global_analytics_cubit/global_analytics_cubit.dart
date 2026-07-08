// lib/features/analytics/logic/global_analytics_cubit/global_analytics_cubit.dart

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/global_analytics_repository.dart';
import 'global_analytics_state.dart';

class GlobalAnalyticsCubit extends Cubit<GlobalAnalyticsState> {
  final GlobalAnalyticsRepository repository;

  GlobalAnalyticsCubit(this.repository) : super(GlobalAnalyticsInitial());

  Future<void> getGlobalDashboard() async {
    try {
      emit(GlobalAnalyticsLoading());
      final dashboard = await repository.getGlobalDashboard();
      emit(GlobalAnalyticsSuccess(dashboard));
    } catch (e) {
      emit(GlobalAnalyticsError(_handleError(e)));
    }
  }

  // Same philosophy as AuthRepositoryImpl/AppConnectionsRepositoryImpl's
  // _handleError, literally — kept identical so error messages look the
  // same everywhere in the app.
  String _handleError(dynamic error) {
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
        return 'Connection timeout. Please check your internet.';
      }

      if (error.type == DioExceptionType.connectionError) {
        return 'No internet connection. Please connect and try again.';
      }

      return 'Network error: ${error.type.name}';
    }

    return 'Unexpected error. Please try again.';
  }
}
