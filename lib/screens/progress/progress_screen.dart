import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/screens/home/bloc/streak/streak_bloc.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:ielts_learning/screens/progress/widgets/overall_progress_card.dart';
import 'package:ielts_learning/screens/progress/widgets/skill_progress_section.dart';
import 'package:ielts_learning/screens/progress/widgets/study_streak_card.dart';
import 'package:ielts_learning/screens/progress/widgets/weekly_activity_chart.dart';
import 'package:ielts_learning/screens/progress/widgets/achievement_section.dart';
import 'package:ielts_learning/screens/progress/widgets/progress_appbar.dart';
import 'package:ielts_learning/screens/progress/widgets/study_time_debug_panel.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  AnimationController? _badgeAnimationController;
  Animation<double>? _badgeScaleAnimation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _badgeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _badgeScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.15,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.15,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 50,
      ),
    ]).animate(_badgeAnimationController!);

    // Load study time data
    context.read<StudyTimeBloc>().add(const StudyTimeEvent.loadStudyTime());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _badgeAnimationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: ProgressAppBar(
        badgeAnimationController: _badgeAnimationController,
        badgeScaleAnimation: _badgeScaleAnimation,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TODO: Debug Panel - XÓA KHI PRODUCTION
            // const StudyTimeDebugPanel(),
            const SizedBox(height: 16),

            // Overall Progress Card
            BlocBuilder<StudyTimeBloc, StudyTimeState>(
              builder: (context, studyTimeState) {
                final totalHours =
                    studyTimeState.studyTime?.totalHours.toInt() ?? 0;
                return OverallProgressCard(
                  currentBand: 6.5,
                  targetBand: 7.5,
                  totalStudyHours: totalHours,
                  daysUntilExam: 24,
                );
              },
            ),

            const SizedBox(height: 24),

            // Study Streak Card
            BlocBuilder<StreakBloc, StreakState>(
              builder: (context, streakState) {
                return BlocBuilder<StudyTimeBloc, StudyTimeState>(
                  builder: (context, studyTimeState) {
                    final currentStreak =
                        streakState.streakResponse?.currentStreak ?? 0;
                    final longestStreak =
                        streakState.streakResponse?.longestStreak ?? 0;
                    final weeklyMinutes =
                        studyTimeState.weeklyStudyTime?.totalWeeklyMinutes ?? 0;

                    return StudyStreakCard(
                      currentStreak: currentStreak,
                      longestStreak: longestStreak,
                      weeklyGoal: 140,
                      weeklyProgress: weeklyMinutes,
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 24),

            // Tab Bar for Overview/Skills
            Container(
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(4),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: AppStyle.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: AppStyle.bodyLarge,
                dividerColor: Colors.transparent,
                tabs: const [Tab(text: 'Overview'), Tab(text: 'Skills')],
              ),
            ),

            const SizedBox(height: 24),

            // Tab Content
            AnimatedBuilder(
              animation: _tabController,
              builder: (context, child) {
                return _tabController.index == 0
                    ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weekly Activity',
                          style: AppStyle.subHeadingMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        BlocBuilder<StudyTimeBloc, StudyTimeState>(
                          builder: (context, studyTimeState) {
                            final weeklyData =
                                studyTimeState.weeklyStudyTime?.weeklyMinutes ??
                                List.filled(7, 0);
                            return WeeklyActivityChart(weeklyData: weeklyData);
                          },
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Achievements',
                          style: AppStyle.subHeadingMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const AchievementSection(),
                        const SizedBox(height: 60),
                      ],
                    )
                    : Column(
                      children: [
                        const SkillProgressSection(),
                        const SizedBox(height: 60),
                      ],
                    );
              },
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
