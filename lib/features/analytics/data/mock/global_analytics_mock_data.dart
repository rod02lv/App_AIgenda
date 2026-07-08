// lib/features/analytics/data/mock/global_analytics_mock_data.dart
//
// MOCK DATA — no backend endpoint exists for app-wide analytics yet
// (only per-workspace `/api/WorkSpaces/{Id}/dashboard` and per-space
// `/api/WorkSpaces/{Id}/Spaces/{Id}/analytics` exist today).
//
// This file is written so swapping it for real data later is mechanical:
// every number/list here is a static getter, so `GlobalAnalyticsScreen` and
// its widgets never touch a hardcoded number directly — they only ever
// read `GlobalAnalyticsMockData.xxx`. When the real endpoint exists, you
// can replace this whole class with a Cubit that emits the same shape
// (same field names) and none of the widgets need to change.
//
// Values below are internally consistent on purpose (task counts actually
// sum up, completion rates are computed from real sub-numbers, not typed
// separately) so it reads as a believable, coherent dashboard.

import 'package:flutter/material.dart';

class MockWorkspaceSummary {
  final String name;
  final String iconCode; // matches WorkspaceIconMapper codes
  final Color color;
  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int todoTasks;
  final int members;

  const MockWorkspaceSummary({
    required this.name,
    required this.iconCode,
    required this.color,
    required this.totalTasks,
    required this.completedTasks,
    required this.inProgressTasks,
    required this.todoTasks,
    required this.members,
  });

  double get completionRate => totalTasks == 0 ? 0 : completedTasks / totalTasks;
}

class MockPriorityTask {
  final String title;
  final String workspaceName;
  final int priority; // 0=Low,1=Medium,2=High,3=Critical — matches TaskPriority
  final DateTime? dueDate;

  const MockPriorityTask({
    required this.title,
    required this.workspaceName,
    required this.priority,
    this.dueDate,
  });
}

class MockActivity {
  final String message;
  final String workspaceName;
  final String accent; // success / warning / error / info
  final DateTime occurredAt;

  const MockActivity({
    required this.message,
    required this.workspaceName,
    required this.accent,
    required this.occurredAt,
  });
}

class MockFocusDay {
  final String day;
  final double hours;

  const MockFocusDay({required this.day, required this.hours});
}

class GlobalAnalyticsMockData {
  GlobalAnalyticsMockData._();

  // ── Overall productivity ────────────────────────────────────
  static const int overallProductivityScore = 78;
  static const int productivityDeltaPercent = 9;

  // ── Workspaces (4, each with real internal breakdown) ───────
  static const List<MockWorkspaceSummary> workspaces = [
    MockWorkspaceSummary(
      name: 'Product Launch',
      iconCode: 'rocket',
      color: Color(0xFF6C4AB6),
      totalTasks: 24,
      completedTasks: 18,
      inProgressTasks: 4,
      todoTasks: 2,
      members: 6,
    ),
    MockWorkspaceSummary(
      name: 'Marketing Team',
      iconCode: 'chart',
      color: Color(0xFF4A90E2),
      totalTasks: 16,
      completedTasks: 10,
      inProgressTasks: 3,
      todoTasks: 3,
      members: 4,
    ),
    MockWorkspaceSummary(
      name: 'Engineering',
      iconCode: 'gear',
      color: Color(0xFF22C55E),
      totalTasks: 32,
      completedTasks: 20,
      inProgressTasks: 8,
      todoTasks: 4,
      members: 8,
    ),
    MockWorkspaceSummary(
      name: 'Personal Tasks',
      iconCode: 'star',
      color: Color(0xFFFF9800),
      totalTasks: 12,
      completedTasks: 9,
      inProgressTasks: 2,
      todoTasks: 1,
      members: 1,
    ),
  ];

  static int get totalWorkspaces => workspaces.length;

  static int get totalTasks =>
      workspaces.fold(0, (sum, w) => sum + w.totalTasks);

  static int get totalCompletedTasks =>
      workspaces.fold(0, (sum, w) => sum + w.completedTasks);

  /// Simple sum for mock purposes — a real implementation would need the
  /// backend to dedupe members who belong to more than one workspace.
  static int get totalMembers =>
      workspaces.fold(0, (sum, w) => sum + w.members);

  static double get overallCompletionRate =>
      totalTasks == 0 ? 0 : totalCompletedTasks / totalTasks;

  // ── Weekly focus time (aggregate across all workspaces) ─────
  static const List<MockFocusDay> weeklyFocus = [
    MockFocusDay(day: 'Mon', hours: 3.5),
    MockFocusDay(day: 'Tue', hours: 4.2),
    MockFocusDay(day: 'Wed', hours: 2.8),
    MockFocusDay(day: 'Thu', hours: 5.1),
    MockFocusDay(day: 'Fri', hours: 3.9),
    MockFocusDay(day: 'Sat', hours: 1.2),
    MockFocusDay(day: 'Sun', hours: 0.5),
  ];

  static double get averageFocusHoursPerDay {
    if (weeklyFocus.isEmpty) return 0;
    final total = weeklyFocus.fold<double>(0, (sum, d) => sum + d.hours);
    return total / weeklyFocus.length;
  }

  // ── Top priorities (aggregated across workspaces) ───────────
  static final List<MockPriorityTask> topPriorities = [
    MockPriorityTask(
      title: 'Fix critical checkout bug',
      workspaceName: 'Engineering',
      priority: 3,
      dueDate: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    MockPriorityTask(
      title: 'Client presentation deck',
      workspaceName: 'Product Launch',
      priority: 2,
      dueDate: DateTime.now().add(const Duration(hours: 20)),
    ),
    MockPriorityTask(
      title: 'Q3 budget review',
      workspaceName: 'Marketing Team',
      priority: 2,
      dueDate: DateTime.now().add(const Duration(days: 2)),
    ),
    MockPriorityTask(
      title: 'Renew dentist appointment',
      workspaceName: 'Personal Tasks',
      priority: 1,
      dueDate: DateTime.now().add(const Duration(days: 4)),
    ),
  ];

  // ── Recent activity (aggregated across workspaces) ──────────
  static final List<MockActivity> recentActivities = [
    MockActivity(
      message: 'Sara completed "Design homepage"',
      workspaceName: 'Product Launch',
      accent: 'success',
      occurredAt: DateTime.now().subtract(const Duration(minutes: 25)),
    ),
    MockActivity(
      message: '3 new tasks added to sprint board',
      workspaceName: 'Engineering',
      accent: 'info',
      occurredAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    MockActivity(
      message: '"Social campaign" is due tomorrow',
      workspaceName: 'Marketing Team',
      accent: 'warning',
      occurredAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    MockActivity(
      message: 'Ahmed joined the workspace',
      workspaceName: 'Engineering',
      accent: 'info',
      occurredAt: DateTime.now().subtract(const Duration(hours: 9)),
    ),
    MockActivity(
      message: '"Fix checkout bug" marked overdue',
      workspaceName: 'Engineering',
      accent: 'error',
      occurredAt: DateTime.now().subtract(const Duration(hours: 14)),
    ),
  ];
}
