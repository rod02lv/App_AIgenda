// lib/features/workspace/presentation/screens/workspace_analytics_screen.dart
//
// شاشة الـ Analytics (تنفيذ الـ mockup اللي بعتيه).
// البيانات كلها جايه من WorkspaceCubit.getDashboard(workspaceId)
// اللي بينادي GET /api/WorkSpaces/{Id}/dashboard.
//
// ⚠️ ملحوظات:
// 1) الـ bottom nav bar (Home / Analytics / + / Work spaces / Profile)
//    مش موجودة هنا - افتراض إن الشاشة دي جوه shell/route فيه bottom nav
//    مشترك عندك بالفعل. لو مش موجود قوليلي.
// 2) الـ avatar اللي في الهيدر بياخد URL اختياري (avatarUrl) - لو معندكيش
//    مصدر بيانات البروفايل جاهز دلوقتي سيبيه null وهيظهر أيقونة افتراضية.
//
// FIXED (against the real WorkspaceDashboardModel you shared):
//   • Removed the duplicate `productivity_score_card.dart` import (was
//     imported twice — once plain, once as `analytics` — and the `analytics.`
//     prefix was used inconsistently).
//   • Added the missing `top_priorities_card.dart` / `recent_activity_card.dart`
//     imports — they were used but never imported.
//   • `dashboard.cards` doesn't exist — the real model calls it `dashboard.stats`,
//     and `stats` only has totalTasks/focusTimeHours/activeSpaces/productivityScore.
//   • `newTasksToday` / `activeCollaborators` have no backing field at all —
//     passed as `null` now (the cards show "—" for these, see
//     dashboard_overview_grid.dart).
//   • `productivityDeltaPercent` has no backing field — passed as `null` now
//     (the delta pill just doesn't render, see productivity_score_card.dart).
//   • `averageFocusHoursPerDay` has no backing field either, but IS honestly
//     derivable from `weeklyFocusTimeDays` (a real average, not fabricated) —
//     computed below instead of reading a field that doesn't exist.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/constants/app_strings.dart';
import '../../data/models/workspace_dashboard_model.dart';
import '../../logic/workspace_cubit/workspace_cubit.dart';
import '../../logic/workspace_cubit/workspace_state.dart';
import '../widgets/workspace_dash_widgets/analytics/dashboard_overview_grid.dart';
import '../widgets/workspace_dash_widgets/analytics/productivity_score_card.dart';
import '../widgets/workspace_dash_widgets/analytics/weekly_focus_time_card.dart';
import '../widgets/workspace_dash_widgets/analytics/top_priorities_card.dart';
import '../widgets/workspace_dash_widgets/analytics/recent_activity_card.dart';


class WorkspaceAnalyticsScreen extends StatefulWidget {
  final int workspaceId;
  final String? avatarUrl;

  const WorkspaceAnalyticsScreen({
    super.key,
    required this.workspaceId,
    this.avatarUrl,
  });

  @override
  State<WorkspaceAnalyticsScreen> createState() =>
      _WorkspaceAnalyticsScreenState();
}

class _WorkspaceAnalyticsScreenState extends State<WorkspaceAnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<WorkspaceCubit>().getDashboard(widget.workspaceId);
  }

  Future<void> _refresh() =>
      context.read<WorkspaceCubit>().getDashboard(widget.workspaceId);

  /// Honest client-side average — `weeklyFocusTimeDays` is real data from
  /// the backend, so this is a real derived number, not a fabricated one.
  /// (The backend has no dedicated `averageFocusHoursPerDay` field.)
  double _averageFocusHours(List<WorkspaceFocusDay> days) {
    if (days.isEmpty) return 0;
    final total = days.fold<double>(0, (sum, d) => sum + d.hours);
    return total / days.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _AnalyticsAppBar(avatarUrl: widget.avatarUrl),
            Expanded(
              child: BlocBuilder<WorkspaceCubit, WorkspaceState>(
                builder: (context, state) {
                  if (state is WorkspaceLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is WorkspaceError) {
                    return _ErrorView(
                      message: state.message,
                      onRetry: _refresh,
                    );
                  }

                  if (state is WorkspaceDashboardSuccess) {
                    final dashboard = state.dashboard;
                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppValues.horizontalPadding,
                          8,
                          AppValues.horizontalPadding,
                          32,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ProductivityScoreCard(
                              score: dashboard.stats.productivityScore,
                              // No backing field yet — see file header.
                              deltaPercent: null,
                            ),
                            const SizedBox(height: 16),
                            DashboardOverviewGrid(
                              totalTasks: dashboard.stats.totalTasks,
                              // No backing field yet — see file header.
                              newTasksToday: null,
                              activeSpaces: dashboard.stats.activeSpaces,
                              // No backing field yet — see file header.
                              activeCollaborators: null,
                            ),
                            const SizedBox(height: 16),
                            WeeklyFocusTimeCard(
                              days: dashboard.weeklyFocusTimeDays,
                              averageFocusHoursPerDay:
                              _averageFocusHours(dashboard.weeklyFocusTimeDays),
                              // TODO: مفيش endpoint بيرجع focusSessions هنا لسه
                              focusSessions: null,
                            ),
                            const SizedBox(height: 16),
                            TopPrioritiesCard(
                              tasks: dashboard.priorityTasks,
                              onTap: (task) {
                                // TODO: navigate لتفاصيل التاسك
                              },
                            ),
                            const SizedBox(height: 16),
                            RecentActivityCard(
                              activities: dashboard.recentActivities,
                              onViewAll: () {
                                // TODO: navigate لكل الـ activity
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsAppBar extends StatelessWidget {
  final String? avatarUrl;

  const _AnalyticsAppBar({this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppValues.horizontalPadding,
        12,
        AppValues.horizontalPadding,
        12,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.primary, size: 18),
          ),
          Expanded(
            child: Text(
              AppStrings.wsAnalytics,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withOpacity(0.15),
            backgroundImage:
            avatarUrl != null ? NetworkImage(avatarUrl!) : null,
            child: avatarUrl == null
                ? const Icon(Icons.person_rounded,
                color: AppColors.primary, size: 18)
                : null,
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppColors.error, size: 36),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppValues.radiusMd - 1),
                ),
                child: Text(
                  AppStrings.wsTryAgain,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
