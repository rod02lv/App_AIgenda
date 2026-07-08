// lib/features/analytics/presentation/widgets/task_composition_card.dart
//
// Replaces the old plain 4-card stats grid — same real data
// (stats.totalTasks/completedTasks/inProgressTasks/todoTasks/overdueTasks),
// presented as a donut instead of a repeat of the same "white card + icon +
// number" pattern already used on the per-workspace analytics screen.
//
// Design note on "overdue": completed + inProgress + todo already sum to
// (approximately) totalTasks — those 3 are mutually exclusive *statuses*.
// "Overdue" is a *different kind* of thing — a task is overdue based on its
// due date, independent of whether it's in-progress or still to-do. So it's
// NOT drawn as a 4th donut slice (that would double-count and make the
// percentages lie) — it's called out separately as an alert banner below
// the donut instead.

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/constants/app_strings.dart';

class TaskCompositionCard extends StatelessWidget {
  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int todoTasks;
  final int overdueTasks;

  const TaskCompositionCard({
    super.key,
    required this.totalTasks,
    required this.completedTasks,
    required this.inProgressTasks,
    required this.todoTasks,
    required this.overdueTasks,
  });

  String get _microCopy {
    if (totalTasks == 0) return AppStrings.anNoTasksYetCreate;
    final rate = completedTasks / totalTasks;
    if (rate >= 0.8) return AppStrings.anCrushingIt;
    if (rate >= 0.5) return AppStrings.anSolidProgress;
    return AppStrings.anLetsGetMoreDone;
  }

  @override
  Widget build(BuildContext context) {
    final segments = [
      _Segment(AppStrings.anCompleted, completedTasks, AppColors.success),
      _Segment(AppStrings.anInProgress, inProgressTasks, AppColors.gradientBlue),
      _Segment(AppStrings.anToDo, todoTasks, const Color(0xFFB8B8CC)),
    ];
    final safeTotal = totalTasks == 0 ? 1 : totalTasks;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppValues.radiusXl),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Task Breakdown',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _microCopy,
            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 18),
          Center(
            child: SizedBox(
              width: 168,
              height: 168,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(168, 168),
                    painter: _DonutPainter(
                      values: segments.map((s) => s.count / safeTotal).toList(),
                      colors: segments.map((s) => s.color).toList(),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$totalTasks',
                        style: GoogleFonts.outfit(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        AppStrings.anTotalTasksCaps,
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: segments
                .map((s) => _LegendItem(
                      label: s.label,
                      count: s.count,
                      color: s.color,
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          _OverdueBanner(overdueTasks: overdueTasks),
        ],
      ),
    );
  }
}

class _Segment {
  final String label;
  final int count;
  final Color color;
  const _Segment(this.label, this.count, this.color);
}

class _LegendItem extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _LegendItem({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 10.5, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _OverdueBanner extends StatelessWidget {
  final int overdueTasks;
  const _OverdueBanner({required this.overdueTasks});

  @override
  Widget build(BuildContext context) {
    final hasOverdue = overdueTasks > 0;
    final color = hasOverdue ? AppColors.error : AppColors.success;
    final text = hasOverdue
        ? (overdueTasks == 1
            ? AppStrings.anTasksOverdueSingle.replaceFirst('%s', overdueTasks.toString())
            : AppStrings.anTasksOverduePlural.replaceFirst('%s', overdueTasks.toString()))
        : AppStrings.anAllCaughtUp;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            hasOverdue ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> values; // each 0..1, need not sum to exactly 1
  final List<Color> colors;
  final double strokeWidth;

  _DonutPainter({
    required this.values,
    required this.colors,
    this.strokeWidth = 18,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = Colors.black.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * pi, false, track);

    double startAngle = -pi / 2;
    const gap = 0.035; // small visual gap between segments
    for (int i = 0; i < values.length; i++) {
      final sweep = (values[i] * 2 * pi) - gap;
      if (sweep <= 0) {
        startAngle += values[i] * 2 * pi;
        continue;
      }
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += values[i] * 2 * pi;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}
