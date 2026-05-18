import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/screens/practice/dashboard/bloc/ranking_bloc.dart';
import 'package:ielts_learning/screens/practice/dashboard/widgets/ranking/global_ranking_card.dart';
import 'package:ielts_learning/screens/practice/dashboard/widgets/ranking/top_performers_list.dart';
import 'package:ielts_learning/screens/practice/dashboard/widgets/ranking/weekly_performance_chart.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class PracticeRanking extends StatefulWidget {
  const PracticeRanking({super.key});

  @override
  State<PracticeRanking> createState() => _PracticeRankingState();
}

class _PracticeRankingState extends State<PracticeRanking> {
  @override
  void initState() {
    super.initState();
    context.read<RankingBloc>().add(
      const RankingEvent.startWatchingRankings(limit: 10),
    );
  }

  @override
  void dispose() {
    context.read<RankingBloc>().add(const RankingEvent.stopWatchingRankings());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RankingBloc, RankingState>(
      builder: (context, state) {
        return _buildRankingContent(state);
      },
    );
  }

  Widget _buildRankingContent(RankingState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.failure != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              Text(
                'Failed to load rankings',
                style: AppStyle.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.failure!.message,
                style: AppStyle.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<RankingBloc>().add(
                    const RankingEvent.startWatchingRankings(limit: 10),
                  );
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final rankings = state.rankingResponse?.rankings ?? [];
    final totalUsers = rankings.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Global Ranking',
          style: AppStyle.subHeadingMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GlobalRankingCard(
          currentUserRanking: rankings.isNotEmpty ? rankings.first : null,
          totalUsers: totalUsers,
        ),
        const SizedBox(height: 24),
        Text(
          'Weekly Performance',
          style: AppStyle.subHeadingMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        const WeeklyPerformanceChart(),
        const SizedBox(height: 24),
        // Top Performers header with reload button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Top Performers',
              style: AppStyle.subHeadingMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap:
                    state.isRefreshing
                        ? null
                        : () {
                          context.read<RankingBloc>().add(
                            const RankingEvent.refreshRankings(),
                          );
                        },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child:
                      state.isRefreshing
                          ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          )
                          : Icon(
                            Icons.refresh_rounded,
                            color: AppColors.primary,
                            size: 24,
                          ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TopPerformersList(rankings: rankings),
        const SizedBox(height: 24),
        // Tips section
        _buildRankingTips(state),
        const SizedBox(height: 30), // Spacing for bottom navigation
      ],
    );
  }

  Widget _buildRankingTips(RankingState state) {
    // Random tips for ranking motivation
    final tips = [
      'Practice consistently to climb the leaderboard. Even 15 minutes daily makes a difference!',
      'Focus on your weak skills to improve your overall ranking score faster.',
      'Complete practice tests to earn more ranking points and improve your position.',
      'Review your mistakes after each practice session to avoid repeating them.',
      'Set a daily goal and track your progress to stay motivated and competitive!',
    ];

    final randomTip = tips[(DateTime.now().day) % tips.length];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: AppColors.warning, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tip of the Day',
                  style: AppStyle.bodySmall.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  randomTip,
                  style: AppStyle.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
