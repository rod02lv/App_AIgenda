// lib/features/analytics/data/models/global_dashboard_model.dart
//
// Matches the REAL, CONFIRMED response of GET /api/WorkSpaces/dashboard
// (captured via Postman):
//
// {
//   "stats": {
//     "totalTasks": 0, "completedTasks": 0, "inProgressTasks": 0,
//     "todoTasks": 0, "overdueTasks": 0, "focusSessionsThisWeek": 0,
//     "focusTimeHours": 0, "focusCompletionRate": 0, "productivityScore": 0
//   },
//   "weeklyFocusTime": { "days": [ ... ] }
// }
//
// Every field in `GlobalDashboardStats` is a DIRECT, CONFIRMED match — no
// guessing needed there (the sample response was all zeros, but the KEY
// NAMES themselves are real and captured, and `totalTasks`/`completedTasks`/
// `inProgressTasks`/`todoTasks`/`stats`/`focusTimeHours`/`productivityScore`/
// `weeklyFocusTime`/`days` already exist as `ApiKeys` constants — reused
// directly below. `overdueTasks`, `focusSessionsThisWeek`, and
// `focusCompletionRate` don't have `ApiKeys` constants yet — add them
// (see the accompanying note) or leave the string literals as-is.
//
// ⚠️ ONE thing is still NOT confirmed: the shape of each item inside
// `weeklyFocusTime.days[]` — the Postman screenshot had that array
// collapsed. `GlobalFocusDay.fromJson` below assumes the same `day`/`hours`
// shape already used by the per-workspace dashboard (`WorkspaceFocusDay`),
// with the same defensive fallbacks. Expand that array in Postman once to
// confirm — if the keys differ, this degrades to empty bars rather than
// crashing, but won't show real data until fixed.
//
// NOT in this response at all (confirmed by its absence): a "New Today"
// count, an "Active Spaces" count, a "Collaborators" count, a priority-task
// list, or a recent-activity list. The global analytics screen keeps mock
// placeholders for "Top Priorities" and "Recent Activity" for exactly this
// reason — there's nothing to wire them to yet.

import '../../../../core/network/api_keys.dart';

class GlobalDashboardStats {
  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int todoTasks;
  final int overdueTasks;
  final int focusSessionsThisWeek;
  final double focusTimeHours;
  final double focusCompletionRate;
  final int productivityScore;

  GlobalDashboardStats({
    required this.totalTasks,
    required this.completedTasks,
    required this.inProgressTasks,
    required this.todoTasks,
    required this.overdueTasks,
    required this.focusSessionsThisWeek,
    required this.focusTimeHours,
    required this.focusCompletionRate,
    required this.productivityScore,
  });

  factory GlobalDashboardStats.fromJson(Map<String, dynamic> json) {
    return GlobalDashboardStats(
      totalTasks: json[ApiKeys.totalTasks] ?? 0,
      completedTasks: json[ApiKeys.completedTasks] ?? 0,
      inProgressTasks: json[ApiKeys.inProgressTasks] ?? 0,
      todoTasks: json[ApiKeys.todoTasks] ?? 0,
      // Not in ApiKeys yet — add `static const overdueTasks = "overdueTasks";`
      // etc. there if you want these centralized like the rest.
      overdueTasks: json['overdueTasks'] ?? 0,
      focusSessionsThisWeek: json['focusSessionsThisWeek'] ?? 0,
      focusTimeHours: (json[ApiKeys.focusTimeHours] ?? 0).toDouble(),
      focusCompletionRate: (json['focusCompletionRate'] ?? 0).toDouble(),
      productivityScore: json[ApiKeys.productivityScore] ?? 0,
    );
  }
}

/// One bar in the global "Weekly Focus Time" chart.
/// ⚠️ Guessed keys ('day'/'hours') — see file header, the array itself
/// wasn't expanded in the captured sample yet.
class GlobalFocusDay {
  final String day;
  final double hours;

  GlobalFocusDay({required this.day, required this.hours});

  factory GlobalFocusDay.fromJson(Map<String, dynamic> json) {
    return GlobalFocusDay(
      day: (json['day'] ?? json['name'] ?? '').toString(),
      hours: ((json['hours'] ?? json['focusHours'] ?? 0) as num).toDouble(),
    );
  }
}

class GlobalDashboardModel {
  final GlobalDashboardStats stats;
  final List<GlobalFocusDay> weeklyFocusDays;

  GlobalDashboardModel({
    required this.stats,
    required this.weeklyFocusDays,
  });

  factory GlobalDashboardModel.fromJson(Map<String, dynamic> json) {
    return GlobalDashboardModel(
      stats: GlobalDashboardStats.fromJson(json[ApiKeys.stats] ?? {}),
      weeklyFocusDays: ((json[ApiKeys.weeklyFocusTime]?[ApiKeys.days]
                  as List?) ??
              [])
          .map((e) => GlobalFocusDay.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
