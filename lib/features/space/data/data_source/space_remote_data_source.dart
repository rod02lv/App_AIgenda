import '../../../../core/models/filter_request.dart';
import '../../../../core/models/paginated_response.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_keys.dart';
import '../../../../core/network/api_service.dart';
import '../models/space_analytics_model.dart';
import '../models/space_model.dart';

class SpaceRemoteDataSource {
  final ApiService apiService;

  SpaceRemoteDataSource(this.apiService);

  Future<PaginatedResponse<SpaceModel>> getSpaces(
      int workspaceId, {
        FilterRequest filter = const FilterRequest(),
      }) async {
    final data = await apiService.get(
      ApiEndpoints.spaces(workspaceId),
      queryParameters: filter.toQueryParams(),
    );
    return PaginatedResponse.fromJson(data, SpaceModel.fromJson);
  }

  Future<SpaceModel> getSpaceById(int workspaceId, String spaceId) async {
    final data = await apiService.get(
      ApiEndpoints.spaceById(workspaceId, spaceId),
    );
    return SpaceModel.fromJson(data);
  }

  Future<List<SpaceModel>> getDeletedSpaces(int workspaceId) async {
    final data = await apiService.get(
      ApiEndpoints.deletedSpaces(workspaceId),
    );
    return (data as List).map((e) => SpaceModel.fromJson(e)).toList();
  }

  Future<void> createSpace({
    required int workspaceId,
    required String name,
    required String description,
    required String iconCode,
    required bool isPublic,
  }) async {
    await apiService.post(
      ApiEndpoints.spaces(workspaceId),
      data: {
        ApiKeys.name: name,
        ApiKeys.description: description,
        ApiKeys.iconCode: iconCode,
        ApiKeys.isPublic: isPublic,
      },
    );
  }

  Future<void> updateSpace({
    required int workspaceId,
    required String spaceId,
    required String name,
    required String description,
    required String iconCode,
    required bool isPublic,
  }) async {
    await apiService.put(
      ApiEndpoints.spaceById(workspaceId, spaceId),
      data: {
        ApiKeys.name: name,
        ApiKeys.description: description,
        ApiKeys.iconCode: iconCode,
        ApiKeys.isPublic: isPublic,
      },
    );
  }

  Future<void> deleteSpace(int workspaceId, String spaceId) async {
    await apiService.delete(ApiEndpoints.spaceById(workspaceId, spaceId));
  }

  Future<void> moveSpace({
    required int workspaceId,
    required String spaceId,
    required int targetWorkspaceId,
  }) async {
    await apiService.put(
      ApiEndpoints.moveSpace(workspaceId, spaceId),
      data: {ApiKeys.targetWorkspaceId: targetWorkspaceId},
    );
  }

  Future<void> restoreSpace(int workspaceId, String spaceId) async {
    await apiService.put(ApiEndpoints.restoreSpace(workspaceId, spaceId));
  }

  // ── ANALYTICS (NEW) ───────────────────────────────────────
  // Days لازم تبقى 7 أو 30 أو 90 بس (بيتعمل validate في الباك)
  Future<SpaceAnalyticsModel> getAnalytics(
      int workspaceId,
      String spaceId, {
        int days = 30,
        String? search,
      }) async {
    final data = await apiService.get(
      ApiEndpoints.spaceAnalytics(workspaceId, spaceId),
      queryParameters: {
        'Days': days,
        if (search != null && search.isNotEmpty) 'Search': search,
      },
    );
    return SpaceAnalyticsModel.fromJson(data);
  }

  // الـ endpoint ده بيرجع ملف CSV خام مش JSON، فمحتاجة الـ apiService
  // يرجع bytes بدل ما يعمل parse كـ JSON.
  // TODO: لو ApiService بتاعك مش عندها method بترجع bytes، ضيفي واحدة
  // زي دي (بافتراض إنها Dio جواها):
  //
  //   Future<Response<List<int>>> getBytes(String path,
  //       {Map<String, dynamic>? queryParameters}) {
  //     return dio.get<List<int>>(
  //       path,
  //       queryParameters: queryParameters,
  //       options: Options(responseType: ResponseType.bytes),
  //     );
  //   }

  // واستخدميها بدل apiService.getBytes هنا.
  Future<SpaceAnalyticsExportResult> exportAnalytics(
      int workspaceId,
      String spaceId, {
        int days = 30,
        String? search,
      }) async {
    final response = await apiService.getBytes(
      ApiEndpoints.spaceAnalyticsExport(workspaceId, spaceId),
      queryParameters: {
        'Days': days,
        if (search != null && search.isNotEmpty) 'Search': search,
      },
    );

    final contentDisposition =
        response.headers.value('content-disposition') ?? '';
    final match =
    RegExp(r'filename="?([^";]+)"?').firstMatch(contentDisposition);
    final fileName = match?.group(1) ??
        'space-analytics-$spaceId-${DateTime.now().millisecondsSinceEpoch}.csv';

    return SpaceAnalyticsExportResult(
      bytes: response.data ?? [],
      fileName: fileName,
      contentType: response.headers.value('content-type') ?? 'text/csv',
    );
  }
}