import '../../../../core/network/api_keys.dart';

// FIXED: added 3 typed classes below (WorkspaceFocusDay,
// WorkspaceRecentActivity, WorkspaceDashboardPriorityTask) so the Analytics
// widgets can consume typed objects instead of raw `List<dynamic>`.
//
// ⚠️ IMPORTANT — the JSON key names inside `.fromJson()` for these 3 new
// classes are BEST-GUESSES based on how the Analytics widgets already use
// the fields (e.g. `RecentActivityCard` reads `.message`/`.accent`/
// `.occurredAt`). I don't have a real sample API response for
// `weeklyFocusTimeDays`/`recentActivities`/`priorityTasks`, so if your
// backend uses different key names, these will silently fall back to
// empty/default values instead of throwing — fix the string keys below to
// match your actual API once you can check a real response.

class DashboardStats {
  final int totalTasks;
  final double focusTimeHours;
  final int activeSpaces;
  final int productivityScore;

  DashboardStats({
    required this.totalTasks,
    required this.focusTimeHours,
    required this.activeSpaces,
    required this.productivityScore,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalTasks: json[ApiKeys.totalTasks] ?? 0,
      focusTimeHours: (json[ApiKeys.focusTimeHours] ?? 0).toDouble(),
      activeSpaces: json[ApiKeys.activeSpaces] ?? 0,
      productivityScore: json[ApiKeys.productivityScore] ?? 0,
    );
  }
}

/// One bar in the "Weekly Focus Time" chart.
/// ⚠️ Guessed keys: 'day', 'hours' — verify against the real API response.
class WorkspaceFocusDay {
  final String day;
  final double hours;

  WorkspaceFocusDay({required this.day, required this.hours});

  factory WorkspaceFocusDay.fromJson(Map<String, dynamic> json) {
    return WorkspaceFocusDay(
      day: (json['day'] ?? json['name'] ?? '').toString(),
      hours: ((json['hours'] ?? json['focusHours'] ?? 0) as num).toDouble(),
    );
  }
}

/// One row in "Recent Activity".
/// ⚠️ Guessed keys: 'message', 'accent', 'occurredAt' — verify against the
/// real API response.
class WorkspaceRecentActivity {
  final String message;
  final String accent; // "success" / "warning" / "error" / "info" / other
  final DateTime occurredAt;

  WorkspaceRecentActivity({
    required this.message,
    required this.accent,
    required this.occurredAt,
  });

  factory WorkspaceRecentActivity.fromJson(Map<String, dynamic> json) {
    return WorkspaceRecentActivity(
      message: (json['message'] ?? json['description'] ?? '').toString(),
      accent: (json['accent'] ?? json['type'] ?? 'default').toString(),
      occurredAt: DateTime.tryParse(
            (json['occurredAt'] ?? json['createdAt'] ?? json['date'] ?? '')
                .toString(),
          ) ??
          DateTime.now(),
    );
  }
}

/// One row in "Top Priorities".
/// ⚠️ Guessed keys: 'title', 'priority' (0=Low..3=Critical), 'dueDate' —
/// verify against the real API response.
class WorkspaceDashboardPriorityTask {
  final String title;
  final int priority;
  final DateTime? dueDate;

  WorkspaceDashboardPriorityTask({
    required this.title,
    required this.priority,
    this.dueDate,
  });

  factory WorkspaceDashboardPriorityTask.fromJson(Map<String, dynamic> json) {
    final rawPriority = json['priority'];
    return WorkspaceDashboardPriorityTask(
      title: (json['title'] ?? json['name'] ?? '').toString(),
      priority: rawPriority is int
          ? rawPriority
          : int.tryParse('$rawPriority') ?? 0,
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'].toString())
          : null,
    );
  }
}

class WorkspaceDashboardModel {
  final DashboardStats stats;
  final List<WorkspaceFocusDay> weeklyFocusTimeDays;
  final List<WorkspaceRecentActivity> recentActivities;
  final List<WorkspaceDashboardPriorityTask> priorityTasks;
  final List<dynamic> spaces;

  WorkspaceDashboardModel({
    required this.stats,
    required this.weeklyFocusTimeDays,
    required this.recentActivities,
    required this.priorityTasks,
    required this.spaces,
  });

  factory WorkspaceDashboardModel.fromJson(Map<String, dynamic> json) {
    return WorkspaceDashboardModel(
      stats: DashboardStats.fromJson(json[ApiKeys.stats] ?? {}),
      weeklyFocusTimeDays: ((json[ApiKeys.weeklyFocusTime]?[ApiKeys.days]
                  as List?) ??
              [])
          .map((e) => WorkspaceFocusDay.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentActivities: ((json[ApiKeys.recentActivities] as List?) ?? [])
          .map((e) =>
              WorkspaceRecentActivity.fromJson(e as Map<String, dynamic>))
          .toList(),
      priorityTasks: ((json[ApiKeys.priorityTasks] as List?) ?? [])
          .map((e) => WorkspaceDashboardPriorityTask.fromJson(
              e as Map<String, dynamic>))
          .toList(),
      spaces: (json[ApiKeys.spaces] as List?) ?? [],
    );
  }
}
