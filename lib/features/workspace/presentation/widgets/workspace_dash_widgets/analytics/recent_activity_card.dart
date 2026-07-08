// lib/features/workspace/presentation/widgets/workspace_dash_widgets/recent_activity_card.dart
//
// ⚠️ ملحوظة عن "accent": الباك بيرجع string ("success" / "warning" / وغيرها)
// بس مفيش عندنا تأكيد كامل لكل القيم الممكنة. الـ mapping تحت أفضل تخمين
// معقول (success=أخضر/تم, warning=برتقالي/تنبيه, غير كده=بنفسجي افتراضي).
// لو الـ backend بيرجع قيم تانية، سهل تضيفيها في _iconFor/_colorFor.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_values.dart';
import '../../../data/models/workspace_dashboard_model.dart';

class RecentActivityCard extends StatelessWidget {
  final List<WorkspaceRecentActivity> activities;
  final VoidCallback? onViewAll;

  const RecentActivityCard({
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
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${dt.day}/${dt.month}/${dt.year}';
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
              Text(
                'RECENT ACTIVITY',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.8,
                ),
              ),
              if (onViewAll != null)
                GestureDetector(
                  onTap: onViewAll,
                  child: Text(
                    'View All',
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
                'No recent activity yet',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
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
                        child: Icon(_iconFor(a.accent),
                            color: AppColors.white, size: 15),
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
                              _timeAgo(a.occurredAt),
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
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
