// lib/features/analytics/presentation/widgets/global_top_priorities_card.dart
//
// ⚠️ STILL MOCK DATA — `GET /api/WorkSpaces/dashboard` (the real, confirmed
// endpoint) returns only `stats` and `weeklyFocusTime`. There is no
// priority-task list in this response at all, so this card has nothing
// real to bind to yet. Kept visible (fed by `GlobalAnalyticsMockData`) so
// the screen still looks complete for documentation/screenshots — replace
// the data source the moment a real endpoint exists.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../data/mock/global_analytics_mock_data.dart';

class GlobalTopPrioritiesCard extends StatelessWidget {
  final List<MockPriorityTask> tasks;
  final void Function(MockPriorityTask task)? onTap;

  const GlobalTopPrioritiesCard({
    super.key,
    required this.tasks,
    this.onTap,
  });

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
    if (due == null) return AppStrings.anNoDueDate;
    final now = DateTime.now();
    final diff = due.difference(now);
    if (diff.isNegative) return AppStrings.anOverdue;
    if (diff.inHours < 24) return AppStrings.anDueInHours.replaceFirst('%s', diff.inHours.toString());
    if (diff.inDays == 1) return AppStrings.anTomorrow;
    return AppStrings.anInDays.replaceFirst('%s', diff.inDays.toString());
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
                AppStrings.anTopPriorities,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const Spacer(),
              Text(
                AppStrings.anPreview,
                style: GoogleFonts.outfit(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                AppStrings.anNoPriorityTasks,
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
              ),
            )
          else
            ...List.generate(tasks.length, (i) {
              final t = tasks[i];
              return _PriorityRow(
                dotColor: _priorityColor(t.priority),
                title: t.title,
                subtitle: '${t.workspaceName} · ${_formatDueDate(t.dueDate)}',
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
                  decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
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
                        style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted),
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
