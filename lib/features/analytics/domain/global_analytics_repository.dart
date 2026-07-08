// lib/features/analytics/domain/global_analytics_repository.dart

import '../data/models/global_dashboard_model.dart';

abstract class GlobalAnalyticsRepository {
  Future<GlobalDashboardModel> getGlobalDashboard();
}
