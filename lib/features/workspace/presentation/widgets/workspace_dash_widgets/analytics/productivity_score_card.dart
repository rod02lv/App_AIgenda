// lib/features/workspace/presentation/widgets/workspace_dash_widgets/productivity_score_card.dart
//
// الكارت الكبير فوق شاشة الـ Analytics - Productivity Score + ring.
// البيانات جايه من WorkspaceDashboardModel.cards.productivityScore
// و WorkspaceDashboardModel.productivityDeltaPercent (+12% vs last week).

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_values.dart';
import 'circular_progress_painter.dart';

class ProductivityScoreCard extends StatelessWidget {
  final int score; // 0-100
  final int deltaPercent; // ممكن يبقى سالب

  const ProductivityScoreCard({
    super.key,
    required this.score,
    required this.deltaPercent,
  });

  String get _headline {
    if (score >= 80) return 'Keep going!';
    if (score >= 50) return 'Good progress';
    return "Let's pick it up";
  }

  @override
  Widget build(BuildContext context) {
    final isUp = deltaPercent >= 0;
    final deltaColor = isUp ? AppColors.success : AppColors.error;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppValues.radiusXl + 4),
        border: Border.all(color: AppColors.primary.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          Text(
            'PRODUCTIVITY SCORE',
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primary.withOpacity(0.65),
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _headline,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: deltaColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUp
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  size: 14,
                  color: deltaColor,
                ),
                const SizedBox(width: 4),
                Text(
                  '${isUp ? '+' : ''}$deltaPercent% vs last week',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: deltaColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: 150,
            height: 150,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(150, 150),
                  painter: CircularProgressPainter(
                    progress: score / 100,
                    color: AppColors.primary,
                    strokeWidth: 10,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$score',
                      style: GoogleFonts.outfit(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      'POINTS',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
