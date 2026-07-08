import 'package:flutter/material.dart';
import '../data/models/workspace_icon.dart';

class WorkspaceIconMapper {
  WorkspaceIconMapper._();

  static const List<WorkspaceIcon> icons = [
    WorkspaceIcon(code: 'briefcase',   icon: Icons.work_rounded,           label: 'Briefcase',   display: '💼'),
    WorkspaceIcon(code: 'rocket',      icon: Icons.rocket_launch_rounded,  label: 'Rocket',      display: '🚀'),
    WorkspaceIcon(code: 'star',        icon: Icons.star_rounded,           label: 'Star',        display: '⭐'),
    WorkspaceIcon(code: 'chart',       icon: Icons.bar_chart_rounded,      label: 'Chart',       display: '📊'),
    WorkspaceIcon(code: 'target',      icon: Icons.sports_basketball_rounded, label: 'Target',   display: '🎯'),
    WorkspaceIcon(code: 'building',    icon: Icons.domain_rounded,         label: 'Building',    display: '🏢'),
    WorkspaceIcon(code: 'people',      icon: Icons.people_rounded,         label: 'People',      display: '👥'),
    WorkspaceIcon(code: 'growth',      icon: Icons.trending_up_rounded,    label: 'Growth',      display: '📈'),
    WorkspaceIcon(code: 'lightning',   icon: Icons.flash_on_rounded,       label: 'Lightning',   display: '⚡'),
    WorkspaceIcon(code: 'puzzle',      icon: Icons.extension_rounded,      label: 'Puzzle',      display: '🧩'),
    WorkspaceIcon(code: 'gear',        icon: Icons.settings_rounded,       label: 'Gear',        display: '⚙️'),
    WorkspaceIcon(code: 'crown',       icon: Icons.workspace_premium_rounded, label: 'Crown',     display: '👑'),
    WorkspaceIcon(code: 'shield',      icon: Icons.security_rounded,       label: 'Shield',      display: '🛡️'),
    WorkspaceIcon(code: 'trophy',      icon: Icons.emoji_events_rounded,   label: 'Trophy',      display: '🏆'),
    WorkspaceIcon(code: 'fire',        icon: Icons.local_fire_department_rounded, label: 'Fire', display: '🔥'),
  ];

  /// من الـ code → IconData (للعرض)
  static IconData getIcon(String code) {
    return icons
        .firstWhere(
          (e) => e.code == code,
      orElse: () => icons.first,
    )
        .icon;
  }

  /// من الـ code → WorkspaceIcon كامل
  static WorkspaceIcon? fromCode(String code) {
    try {
      return icons.firstWhere((e) => e.code == code);
    } catch (_) {
      return null;
    }
  }
}

