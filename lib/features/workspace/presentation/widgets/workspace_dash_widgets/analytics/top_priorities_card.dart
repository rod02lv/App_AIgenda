// lib/features/workspace/presentation/widgets/workspace_dash_widgets/top_priorities_card.dart
//
// FIXED: `tasks` is now typed as `List<WorkspaceDashboardPriorityTask>`
// (that class lives in workspace_dashboard_model.dart — it didn't exist
// before, which is why this didn't compile). Verify the import path below
// actually matches where workspace_dashboard_model.dart lives in your
// project. `priority` is now a plain non-nullable `int` straight from the
// model (parsing/fallback already happens in `.fromJson`).

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../core/constants/app_colors.dart';
import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/app_strings.dart';
import '../../../../data/models/workspace_dashboard_model.dart';



class TopPrioritiesCard extends StatelessWidget {
  final List<WorkspaceDashboardPriorityTask> tasks;
  final void Function(WorkspaceDashboardPriorityTask task)? onTap;

  const TopPrioritiesCard({
    super.key,
    required this.tasks,
    this.onTap,
  });

  // Priority: 0 Low, 1 Medium, 2 High, 3 Critical
  Color _priorityColor(int priority) {
    switch (priority) {
      case 3:
        return AppColors.error;
      case 2:
        return AppColors.warning;
      case 1:
        return AppColors.primary;
      default:
        return AppColors.textMuted;
    }
  }

  String _formatDueDate(DateTime? due) {
    if (due == null) return AppStrings.wsNoDueDate;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final diffDays = dueDay.difference(today).inDays;

    if (diffDays == 0) {
      final diff = due.difference(now);
      if (diff.inHours.abs() < 1) {
        return 'Due in ${diff.inMinutes.abs()} min';
      }
      return diff.isNegative
          ? 'Overdue by ${diff.inHours.abs()}h'
          : 'Due in ${diff.inHours}h';
    }
    if (diffDays == 1) {
      return 'Tomorrow, ${_formatTime(due)}';
    }
    if (diffDays < 0) {
      return 'Overdue - ${_formatDate(due)}';
    }
    return _formatDate(due);
  }

  String _formatTime(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final period = d.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  static const _weekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  String _formatDate(DateTime d) {
    final weekday = _weekDays[d.weekday - 1];
    final month = _months[d.month - 1];
    return '$weekday, $month ${d.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppValues.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.priority_high_rounded,
                  color: AppColors.warning, size: 18),
              const SizedBox(width: 6),
              Text(
                AppStrings.wsTopPriorities,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                AppStrings.wsNoPriorityTasks,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            )
          else
            ...List.generate(tasks.length, (i) {
              final t = tasks[i];
              return _PriorityRow(
                dotColor: _priorityColor(t.priority),
                title: t.title,
                subtitle: _formatDueDate(t.dueDate),
                showDivider: i != tasks.length - 1,
                onTap: onTap == null ? null : () => onTap!(t),
              );
            }),
        ],
      ),
    );
  }
}

class _PriorityRow extends StatelessWidget {
  final Color dotColor;
  final String title;
  final String subtitle;
  final bool showDivider;
  final VoidCallback? onTap;

  const _PriorityRow({
    required this.dotColor,
    required this.title,
    required this.subtitle,
    required this.showDivider,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration:
                  BoxDecoration(color: dotColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    color: AppColors.textMuted.withOpacity(0.4), size: 18),
              ],
            ),
          ),
          if (showDivider)
            Divider(height: 1, color: AppColors.cardBorder.withOpacity(0.6)),
        ],
      ),
    );
  }
}
