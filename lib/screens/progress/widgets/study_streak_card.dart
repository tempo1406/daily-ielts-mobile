import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/common/widgets/pie_chart.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class StudyStreakCard extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;
  final int weeklyGoal;
  final int weeklyProgress;

  const StudyStreakCard({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
    required this.weeklyGoal,
    required this.weeklyProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientOrangeLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Study Streak',
                      style: AppStyle.subHeadingMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Keep up the great work!',
                      style: AppStyle.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Streak Stats
          Row(
            children: [
              Expanded(
                child: _StreakStat(
                  icon: Icons.whatshot_rounded,
                  value: '$currentStreak',
                  label: 'Current Streak',
                  color: AppColors.orange,
                  backgroundColor: const Color(0xFFFFEBEE),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StreakStat(
                  icon: Icons.emoji_events_rounded,
                  value: '$longestStreak',
                  label: 'Longest Streak',
                  color: const Color(0xFFFFB86C),
                  backgroundColor: const Color(0xFFFFF4E6),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Weekly Goal
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.backgroundSecondary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                PieChart(
                  progress: weeklyProgress / weeklyGoal,
                  size: 60,
                  strokeWidth: 6,
                  progressColor: AppColors.gradientBlueLight,
                  showCenterText: true,
                  valueTextColor: AppColors.blue,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly Goal',
                        style: AppStyle.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$weeklyProgress / $weeklyGoal minutes',
                        style: AppStyle.bodyRegular.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: weeklyProgress / weeklyGoal,
                          backgroundColor: AppColors.border.withValues(
                            alpha: 0.3,
                          ),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.blue,
                          ),
                          minHeight: 6,
                        ),
                      ),
                    ],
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

class _StreakStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color backgroundColor;

  const _StreakStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppStyle.headingMedium.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppStyle.bodySmall.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
