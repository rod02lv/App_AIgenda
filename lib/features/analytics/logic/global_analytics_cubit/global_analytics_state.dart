// lib/features/analytics/logic/global_analytics_cubit/global_analytics_state.dart

import '../../data/models/global_dashboard_model.dart';

abstract class GlobalAnalyticsState {}

class GlobalAnalyticsInitial extends GlobalAnalyticsState {}

class GlobalAnalyticsLoading extends GlobalAnalyticsState {}

class GlobalAnalyticsSuccess extends GlobalAnalyticsState {
  final GlobalDashboardModel dashboard;
  GlobalAnalyticsSuccess(this.dashboard);
}

class GlobalAnalyticsError extends GlobalAnalyticsState {
  final String message;
  GlobalAnalyticsError(this.message);
}
