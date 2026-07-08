// lib/features/analytics/data/data_source/global_analytics_remote_data_source.dart
//
// Calls the real, confirmed endpoint: GET /api/WorkSpaces/dashboard
// (no workspace id — this is the all-workspaces aggregate, different from
// `TaskRemoteDataSource`'s per-workspace `GET /api/WorkSpaces/{id}/dashboard`).
//
// ⚠️ You need to add this endpoint constant yourself in api_endpoints.dart
// (can't edit your live file directly from here) — add it right next to
// `workspaceDashboard`:
//
//   static const String globalDashboard = '/api/WorkSpaces/dashboard';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../models/global_dashboard_model.dart';

class GlobalAnalyticsRemoteDataSource {
  final ApiService apiService;

  GlobalAnalyticsRemoteDataSource(this.apiService);

  Future<GlobalDashboardModel> getGlobalDashboard() async {
    final data = await apiService.get(ApiEndpoints.globalDashboard);
    return GlobalDashboardModel.fromJson(data);
  }
}
