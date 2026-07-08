// lib/features/task/enums/task_priority.dart
//
// FIXED — this enum previously had 5 values (none=0, low=1, medium=2,
// high=3, critical=4), but the real backend `TaskPriority` enum (confirmed
// via Swagger) only has 4 values: 0=Low, 1=Medium, 2=High, 3=Critical.
// There is no "none".
//
// Combined with `task_remote_data_source.dart` sending `priority + 1`,
// this meant:
//   - Selecting "Low" (old index 1) sent 2 → backend read it as "High"
//   - Selecting "Medium" (old index 2) sent 3 → backend read it as "Critical"
//   - Selecting "High" (old index 3) sent 4 → OUT OF RANGE (backend max is 3)
//   - Selecting "Critical" (old index 4) sent 5 → OUT OF RANGE
// i.e. every priority except possibly the default was either wrong or
// rejected outright. Now that this enum's indices (0-3) match the backend
// 1:1, `task_remote_data_source.dart` sends `priority` directly with no
// offset — see that file's own fix.

enum TaskPriority {
  low,      // 0
  medium,   // 1
  high,     // 2
  critical; // 3

  static TaskPriority fromInt(int value) =>
      TaskPriority.values[value.clamp(0, TaskPriority.values.length -1)];

  int toInt() => index;

  String get label => switch (this) {
    TaskPriority.low      => 'Low',
    TaskPriority.medium   => 'Medium',
    TaskPriority.high     => 'High',
    TaskPriority.critical => 'Urgent',
  };
}
