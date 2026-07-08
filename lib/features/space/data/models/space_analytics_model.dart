// lib/features/space/data/models/space_analytics_model.dart
//
// NEW: يقابل الـ 2 endpoints الجداد في الباك:
//   GET /api/WorkSpaces/{WorkspaceId}/Spaces/{Id}/analytics
//   GET /api/WorkSpaces/{WorkspaceId}/Spaces/{Id}/analytics/export
//
// ملاحظة: الـ keys هنا كلها camelCase عادي ومفيش أي حاجة غريبة
// (عكس workspace_dashboard_model.dart)، فاستخدمت string literals مباشرة
// عشان الملف يبقى مستقل وميحتاجش تعديل في ApiKeys دلوقتي.
// لو حابة تدمجيها مع ApiKeys.dart، الأسماء دي: spaceId, spaceName, isActive,
// daysRange, totalTasks, completedTasks, taskCompletionTrend, label, planned,
// completed, priorityDistribution, count, percent, teamProductivity, userId,
// memberName, avatarUrl, completedTasks.

class TaskCompletionTrendPoint {
  final String label;
  final int planned;
  final int completed;

  TaskCompletionTrendPoint({
    required this.label,
    required this.planned,
    required this.completed,
  });

  factory TaskCompletionTrendPoint.fromJson(Map<String, dynamic> json) {
    return TaskCompletionTrendPoint(
      label: json['label'] ?? '',
      planned: json['planned'] ?? 0,
      completed: json['completed'] ?? 0,
    );
  }
}

class PriorityDistributionItem {
  final String label;
  final int count;
  final double percent;

  PriorityDistributionItem({
    required this.label,
    required this.count,
    required this.percent,
  });

  factory PriorityDistributionItem.fromJson(Map<String, dynamic> json) {
    return PriorityDistributionItem(
      label: json['label'] ?? '',
      count: json['count'] ?? 0,
      percent: (json['percent'] ?? 0).toDouble(),
    );
  }
}

class TeamProductivityItem {
  final String userId;
  final String memberName;
  final String? avatarUrl;
  final int completedTasks;

  TeamProductivityItem({
    required this.userId,
    required this.memberName,
    this.avatarUrl,
    required this.completedTasks,
  });

  factory TeamProductivityItem.fromJson(Map<String, dynamic> json) {
    return TeamProductivityItem(
      userId: json['userId'] ?? '',
      memberName: json['memberName'] ?? '',
      avatarUrl: json['avatarUrl'],
      completedTasks: json['completedTasks'] ?? 0,
    );
  }
}

class SpaceAnalyticsModel {
  final String spaceId;
  final String spaceName;
  final bool isActive;
  final int daysRange;
  final int totalTasks;
  final int completedTasks;
  final List<TaskCompletionTrendPoint> taskCompletionTrend;
  final List<PriorityDistributionItem> priorityDistribution;
  final List<TeamProductivityItem> teamProductivity;

  SpaceAnalyticsModel({
    required this.spaceId,
    required this.spaceName,
    required this.isActive,
    required this.daysRange,
    required this.totalTasks,
    required this.completedTasks,
    required this.taskCompletionTrend,
    required this.priorityDistribution,
    required this.teamProductivity,
  });

  factory SpaceAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return SpaceAnalyticsModel(
      spaceId: json['spaceId']?.toString() ?? '',
      spaceName: json['spaceName'] ?? '',
      isActive: json['isActive'] ?? false,
      daysRange: json['daysRange'] ?? 30,
      totalTasks: json['totalTasks'] ?? 0,
      completedTasks: json['completedTasks'] ?? 0,
      taskCompletionTrend: (json['taskCompletionTrend'] as List? ?? [])
          .map((e) => TaskCompletionTrendPoint.fromJson(e))
          .toList(),
      priorityDistribution: (json['priorityDistribution'] as List? ?? [])
          .map((e) => PriorityDistributionItem.fromJson(e))
          .toList(),
      teamProductivity: (json['teamProductivity'] as List? ?? [])
          .map((e) => TeamProductivityItem.fromJson(e))
          .toList(),
    );
  }
}

// نتيجة الـ export: مش JSON، ملف CSV خام جاي من الباك (byte[] + fileName + contentType)
// شايفينها في الـ response headers: content-disposition: attachment; filename=...
class SpaceAnalyticsExportResult {
  final List<int> bytes;
  final String fileName;
  final String contentType;

  SpaceAnalyticsExportResult({
    required this.bytes,
    required this.fileName,
    required this.contentType,
  });
}
