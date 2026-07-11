// lib/features/analytics/presentation/widgets/workspace_breakdown_card.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_values.dart';
import '../../../workspace/utils/workspace_icon_mapper.dart';
import '../../data/mock/global_analytics_mock_data.dart';

class WorkspaceBreakdownCard extends StatelessWidget {
  final MockWorkspaceSummary workspace;
  final VoidCallback? onTap;

  const WorkspaceBreakdownCard({
    super.key,
    required this.workspace,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final icon = WorkspaceIconMapper.getIcon(workspace.iconCode);
    final percent = (workspace.completionRate * 100).round();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppValues.radiusXl),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppValues.radiusXl),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: [
            BoxShadow(
              color: workspace.color.withOpacity(0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: workspace.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: workspace.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workspace.name,
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${workspace.totalTasks} tasks · ${workspace.members} members',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '$percent%',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: workspace.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: workspace.completionRate,
                minHeight: 7,
                backgroundColor: workspace.color.withOpacity(0.10),
                valueColor: AlwaysStoppedAnimation(workspace.color),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _MiniStat(
                  label: AppStrings.anToDo,
                  count: workspace.todoTasks,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 16),
                _MiniStat(
                  label: AppStrings.anInProgress,
                  count: workspace.inProgressTasks,
                  color: AppColors.gradientBlue,
                ),
                const SizedBox(width: 16),
                _MiniStat(
                  label: AppStrings.anDone,
                  count: workspace.completedTasks,
                  color: AppColors.success,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          '$count $label',
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
