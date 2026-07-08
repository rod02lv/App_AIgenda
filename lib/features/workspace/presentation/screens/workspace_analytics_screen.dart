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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';
import '../../logic/workspace_cubit/workspace_cubit.dart';
import '../../logic/workspace_cubit/workspace_state.dart';
import '../widgets/workspace_dash_widgets/dashboard_overview_grid.dart';
import '../widgets/workspace_dash_widgets/productivity_score_card.dart';
import '../widgets/workspace_dash_widgets/recent_activity_card.dart';
import '../widgets/workspace_dash_widgets/top_priorities_card.dart';
import '../widgets/workspace_dash_widgets/weekly_focus_time_card.dart';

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
                              score: dashboard.cards.productivityScore,
                              deltaPercent: dashboard.productivityDeltaPercent,
                            ),
                            const SizedBox(height: 16),
                            DashboardOverviewGrid(
                              totalTasks: dashboard.cards.totalTasks,
                              newTasksToday: dashboard.cards.newTasksToday,
                              activeSpaces: dashboard.cards.activeSpaces,
                              activeCollaborators:
                                  dashboard.cards.activeCollaborators,
                            ),
                            const SizedBox(height: 16),
                            WeeklyFocusTimeCard(
                              days: dashboard.weeklyFocusTimeDays,
                              averageFocusHoursPerDay:
                                  dashboard.cards.averageFocusHoursPerDay,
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
              'Analytics',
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
                  'Retry',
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
