import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class ProfileStatsCard extends StatelessWidget {
  final int currentStreak;
  final int totalStudyHours;
  final int totalStudyMinutes;
  final double currentBand;
  final int completedTests;

  const ProfileStatsCard({
    super.key,
    required this.currentStreak,
    required this.totalStudyHours,
    required this.totalStudyMinutes,
    required this.currentBand,
    required this.completedTests,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Stats',
            style: AppStyle.subHeadingMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: AppColors.orange,
                  value: '$currentStreak',
                  label: 'Day Streak',
                  gradient: AppColors.gradientOrangeLight,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.access_time_rounded,
                  iconColor: AppColors.blue,
                  value:
                      totalStudyMinutes >= 60
                          ? '${(totalStudyMinutes / 60).toStringAsFixed(1)}h'
                          : '${totalStudyMinutes}m',
                  label: 'Study Time',
                  gradient: AppColors.gradientBlueLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.trending_up_rounded,
                  iconColor: AppColors.green,
                  value: '$currentBand',
                  label: 'Current Band',
                  gradient: LinearGradient(
                    colors: [
                      AppColors.green,
                      AppColors.green.withValues(alpha: 0.7),
                    ],
                    begin: Alignment.bottomRight,
                    end: Alignment.topLeft,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.quiz_rounded,
                  iconColor: AppColors.primary,
                  value: '$completedTests',
                  label: 'Tests Done',
                  gradient: AppColors.gradientPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required Gradient gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppStyle.subHeadingMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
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

extension GradientOpacity on Gradient {
  Gradient withOpacity(double opacity) {
    if (this is LinearGradient) {
      final linearGradient = this as LinearGradient;
      return LinearGradient(
        colors:
            linearGradient.colors
                .map((color) => color.withValues(alpha: opacity))
                .toList(),
        begin: linearGradient.begin,
        end: linearGradient.end,
      );
    }
    return this;
  }
}
