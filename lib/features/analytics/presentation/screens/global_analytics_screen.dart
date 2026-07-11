// lib/features/analytics/presentation/screens/global_analytics_screen.dart
//
// The app-wide "Analytics" tab (bottom nav, index 1) — performance across
// ALL workspaces, not one. Wired to the REAL, confirmed endpoint:
// GET /api/WorkSpaces/dashboard (see global_dashboard_model.dart header for
// the exact confirmed response shape).
//
// What's REAL here (comes straight from the API):
//   - Productivity score (stats.productivityScore)
//   - Total / Completed / In Progress / Overdue task counts
//   - Weekly focus time bars + focus session count (stats.focusSessionsThisWeek)
//   - Average focus hours/day (computed client-side from the real days list)
//
// What's STILL MOCK (no endpoint returns this yet — see
// global_analytics_mock_data.dart):
//   - Per-workspace breakdown list ("Your Workspaces")
//   - Top Priorities
//   - Recent Activity
// Both mock sections are visually tagged "PREVIEW" so nobody mistakes them
// for real data later.
//
// ⚠️ Setup needed before this compiles (can't edit your live files from
// here — see the accompanying integration notes):
//   1. Add `static const String globalDashboard = '/api/WorkSpaces/dashboard';`
//      to api_endpoints.dart
//   2. Register GlobalAnalyticsRemoteDataSource / GlobalAnalyticsRepository /
//      GlobalAnalyticsCubit in dependency_injection.dart
//   3. Add a route + wire `onAnalyticsTap` in home_screen.dart /
//      workspaces_screen.dart / profile_screen.dart's AppBottomNav

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../config/dependency_injection.dart';
import '../../../../config/routes/route_names.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_values.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../logic/global_analytics_cubit/global_analytics_cubit.dart';
import '../../logic/global_analytics_cubit/global_analytics_state.dart';
import '../../data/mock/global_analytics_mock_data.dart';
import '../widgets/overall_score_card.dart';
import '../widgets/global_stats_grid.dart';
import '../widgets/global_weekly_focus_card.dart';
import '../widgets/workspace_breakdown_card.dart';
import '../widgets/global_top_priorities_card.dart';
import '../widgets/global_recent_activity_card.dart';
import '../../../../core/constants/app_strings.dart';

class GlobalAnalyticsScreen extends StatefulWidget {
  final String? avatarUrl;

  const GlobalAnalyticsScreen({super.key, this.avatarUrl});

  @override
  State<GlobalAnalyticsScreen> createState() => _GlobalAnalyticsScreenState();
}

class _GlobalAnalyticsScreenState extends State<GlobalAnalyticsScreen> {
  late final GlobalAnalyticsCubit _cubit;
  final int _navIndex = 1; // Analytics tab

  @override
  void initState() {
    super.initState();
    _cubit = getIt<GlobalAnalyticsCubit>()..getGlobalDashboard();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _refresh() => _cubit.getGlobalDashboard();

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(avatarUrl: widget.avatarUrl),
              Expanded(
                child: BlocBuilder<GlobalAnalyticsCubit, GlobalAnalyticsState>(
                  builder: (context, state) {
                    if (state is GlobalAnalyticsLoading ||
                        state is GlobalAnalyticsInitial) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is GlobalAnalyticsError) {
                      return _ErrorView(
                        message: state.message,
                        onRetry: _refresh,
                      );
                    }

                    if (state is GlobalAnalyticsSuccess) {
                      final dashboard = state.dashboard;
                      return RefreshIndicator(
                        onRefresh: _refresh,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            AppValues.horizontalPadding,
                            8,
                            AppValues.horizontalPadding,
                            110, // clears the docked FAB / nav bar
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              OverallScoreCard(
                                score: dashboard.stats.productivityScore,
                                deltaPercent: null, // not in the real response
                              ),
                              const SizedBox(height: 16),
                              GlobalStatsGrid(
                                totalTasks: dashboard.stats.totalTasks,
                                completedTasks: dashboard.stats.completedTasks,
                                inProgressTasks:
                                    dashboard.stats.inProgressTasks,
                                overdueTasks: dashboard.stats.overdueTasks,
                              ),
                              const SizedBox(height: 16),
                              GlobalWeeklyFocusCard(
                                days: dashboard.weeklyFocusDays,
                                focusSessions:
                                    dashboard.stats.focusSessionsThisWeek,
                              ),
                              const SizedBox(height: 20),
                              _SectionLabel(
                                AppStrings.anYourWorkspaces,
                                preview: true,
                              ),
                              const SizedBox(height: 10),
                              ...GlobalAnalyticsMockData.workspaces.map(
                                (w) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: WorkspaceBreakdownCard(workspace: w),
                                ),
                              ),
                              const SizedBox(height: 4),
                              GlobalTopPrioritiesCard(
                                tasks: GlobalAnalyticsMockData.topPriorities,
                                onTap: (_) {},
                              ),
                              const SizedBox(height: 16),
                              GlobalRecentActivityCard(
                                activities:
                                    GlobalAnalyticsMockData.recentActivities,
                                onViewAll: () {},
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
        floatingActionButton: AppBottomNav.fab(
          onTap: () => context.push(RouteNames.chatBot), // push مش go
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: AppBottomNav(
          currentIndex: _navIndex,
          onTap: (_) {},
          onHomeTap: () => context.go(RouteNames.home),
          onWorkspacesTap: () => context.go(RouteNames.workspaces),
          onProfileTap: () => context.go(RouteNames.profile),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool preview;
  const _SectionLabel(this.text, {this.preview = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          text,
          style: GoogleFonts.outfit(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
            letterSpacing: 0.4,
          ),
        ),
        if (preview) ...[
          const SizedBox(width: 8),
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
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final String? avatarUrl;
  const _Header({this.avatarUrl});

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
          // Matches the mockup's back arrow, but since this is a flat
          // bottom-nav tab (context.go, not a pushed route) there's
          // nothing to "pop" — routes it to Home instead.
          GestureDetector(
            onTap: () => context.go(RouteNames.home),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.primary,
              size: 18,
            ),
          ),
          Expanded(
            child: Text(
              AppStrings.anAnalyticsTitle,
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
            backgroundImage: avatarUrl != null
                ? NetworkImage(avatarUrl!)
                : null,
            child: avatarUrl == null
                ? const Icon(
                    Icons.person_rounded,
                    color: AppColors.primary,
                    size: 18,
                  )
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
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 36,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppValues.radiusMd - 1),
                ),
                child: Text(
                  AppStrings.anRetry,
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
