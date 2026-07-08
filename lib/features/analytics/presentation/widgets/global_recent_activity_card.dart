// lib/features/analytics/presentation/widgets/global_recent_activity_card.dart
//
// ⚠️ STILL MOCK DATA — same reason as global_top_priorities_card.dart: the
// real, confirmed `GET /api/WorkSpaces/dashboard` response has no activity
// feed at all. Kept visible for completeness — swap the data source once a
// real endpoint exists.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../data/mock/global_analytics_mock_data.dart';

class GlobalRecentActivityCard extends StatelessWidget {
  final List<MockActivity> activities;
  final VoidCallback? onViewAll;

  const GlobalRecentActivityCard({
    super.key,
    required this.activities,
    this.onViewAll,
  });

  Color _colorFor(String accent) {
    switch (accent.toLowerCase()) {
      case 'success':
        return AppColors.success;
      case 'warning':
        return AppColors.warning;
      case 'error':
      case 'danger':
        return AppColors.error;
      case 'info':
        return AppColors.gradientBlue;
      default:
        return AppColors.primary;
    }
  }

  IconData _iconFor(String accent) {
    switch (accent.toLowerCase()) {
      case 'success':
        return Icons.check_rounded;
      case 'warning':
        return Icons.timer_outlined;
      case 'error':
      case 'danger':
        return Icons.priority_high_rounded;
      case 'info':
        return Icons.person_add_alt_1_rounded;
      default:
        return Icons.edit_outlined;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return AppStrings.anJustNow;
    if (diff.inMinutes < 60) return AppStrings.anMinutesAgo.replaceFirst('%s', diff.inMinutes.toString());
    if (diff.inHours < 24) return AppStrings.anHoursAgo.replaceFirst('%s', diff.inHours.toString());
    if (diff.inDays == 1) return AppStrings.anYesterday;
    return AppStrings.anDaysAgo.replaceFirst('%s', diff.inDays.toString());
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    AppStrings.anRecentActivity,
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.anPreview,
                    style: GoogleFonts.outfit(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted.withOpacity(0.6),
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
              if (onViewAll != null)
                GestureDetector(
                  onTap: onViewAll,
                  child: Text(
                    AppStrings.anViewAll,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (activities.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                AppStrings.anNoRecentActivityYet,
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
              ),
            )
          else
            ...activities.map((a) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: _colorFor(a.accent),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(_iconFor(a.accent), color: AppColors.white, size: 15),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.message,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${a.workspaceName} · ${_timeAgo(a.occurredAt)}',
                              style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}
