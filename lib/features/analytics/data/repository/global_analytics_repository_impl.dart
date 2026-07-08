// lib/features/analytics/data/repository/global_analytics_repository_impl.dart

import '../../domain/global_analytics_repository.dart';
import '../data_source/global_analytics_remote_data_source.dart';
import '../models/global_dashboard_model.dart';

class GlobalAnalyticsRepositoryImpl implements GlobalAnalyticsRepository {
  final GlobalAnalyticsRemoteDataSource remote;

  GlobalAnalyticsRepositoryImpl(this.remote);

  @override
  Future<GlobalDashboardModel> getGlobalDashboard() =>
      remote.getGlobalDashboard();
}
