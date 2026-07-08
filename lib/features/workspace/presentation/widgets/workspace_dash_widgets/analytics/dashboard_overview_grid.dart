// lib/features/workspace/presentation/widgets/workspace_dash_widgets/dashboard_overview_grid.dart
//
// شبكة الـ 4 كروت (Total Tasks / New Today / Active Spaces / Collaborators)
// البيانات جايه من WorkspaceDashboardModel.stats
//
// FIXED: `WorkspaceDashboardModel.stats` (the real, current model) only has
// totalTasks/focusTimeHours/activeSpaces/productivityScore — there's no
// `newTasksToday` or `activeCollaborators` field on the backend yet.
// `newTasksToday` and `activeCollaborators` are now nullable and show "—"
// until those fields exist, instead of requiring fabricated data.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../core/constants/app_colors.dart';
import '../../../../../../core/constants/app_values.dart';
import '../../../../../../core/constants/app_strings.dart';


class DashboardOverviewGrid extends StatelessWidget {
  final int totalTasks;
  final int? newTasksToday;
  final int activeSpaces;
  final int? activeCollaborators;

  const DashboardOverviewGrid({
    super.key,
    required this.totalTasks,
    this.newTasksToday,
    required this.activeSpaces,
    this.activeCollaborators,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _OverviewStatCard(
                icon: Icons.checklist_rounded,
                value: '$totalTasks',
                label: AppStrings.wsTotalTasks,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _OverviewStatCard(
                icon: Icons.add_task_rounded,
                value: newTasksToday != null ? '$newTasksToday' : '—',
                label: AppStrings.wsNewToday,
                color: AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _OverviewStatCard(
                icon: Icons.hub_rounded,
                value: '$activeSpaces',
                label: AppStrings.wsActiveSpaces,
                color: AppColors.gradientBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _OverviewStatCard(
                icon: Icons.people_alt_rounded,
                value:
                activeCollaborators != null ? '$activeCollaborators' : '—',
                label: AppStrings.wsCollaborators,
                color: AppColors.success,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OverviewStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _OverviewStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppValues.radiusSm - 2),
            ),
            child: Icon(icon, color: color, size: AppValues.iconSize - 2),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
