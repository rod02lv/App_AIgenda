// lib/features/workspace/presentation/widgets/workspace_dash_widgets/weekly_focus_time_card.dart
//
// كارت الـ Weekly Focus Time (bar chart + avg hours + focus sessions).
//
// ⚠️ ملحوظة: WorkspaceDashboardModel.cards (بتاعة GET /api/WorkSpaces/{Id}/dashboard)
// معندهاش field لعدد الـ "Focus Sessions" (زي ما موجود في السكرين شاشة "14 total").
// الـ field ده موجود بس في endpoint التاني (الـ Global "Get-All Dashboard" -
// focusSessionsThisWeek). لحد ما الباك يضيفوها هنا، الـ widget بتاخد
// focusSessions كـ int? اختياري وبتعرض "—" لو null.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_values.dart';
import '../../../data/models/workspace_dashboard_model.dart';

class WeeklyFocusTimeCard extends StatelessWidget {
  final List<WorkspaceFocusDay> days;
  final double averageFocusHoursPerDay;
  final int? focusSessions; // TODO: مش متوفرة من الباك دلوقتي (شوفي الملحوظة فوق)

  const WeeklyFocusTimeCard({
    super.key,
    required this.days,
    required this.averageFocusHoursPerDay,
    this.focusSessions,
  });

  @override
  Widget build(BuildContext context) {
    final totalHours = days.fold<double>(0, (sum, d) => sum + d.hours);
    final maxHours = days.isEmpty
        ? 1.0
        : days.map((d) => d.hours).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(18),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Focus Time',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${totalHours.toStringAsFixed(totalHours.truncateToDouble() == totalHours ? 0 : 1)}h Total',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (days.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No focus sessions this week yet',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 110,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(days.length, (i) {
                  final d = days[i];
                  final ratio = maxHours == 0 ? 0.0 : (d.hours / maxHours);
                  final isPeak = d.hours == maxHours && maxHours > 0;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: ratio.clamp(0.04, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(
                                      isPeak ? 1.0 : 0.28 + (ratio * 0.4),
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _dayLetter(d.day),
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          const SizedBox(height: 18),
          Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _FooterStat(
                  label: 'AVG FOCUS HOURS',
                  value:
                      '${averageFocusHoursPerDay.toStringAsFixed(1)}h / day',
                ),
              ),
              Container(width: 1, height: 30, color: AppColors.cardBorder),
              Expanded(
                child: _FooterStat(
                  label: 'FOCUS SESSIONS',
                  value: focusSessions != null ? '$focusSessions total' : '—',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _dayLetter(String day) {
    if (day.isEmpty) return '?';
    return day.trim()[0].toUpperCase();
  }
}

class _FooterStat extends StatelessWidget {
  final String label;
  final String value;

  const _FooterStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}
