import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class AchievementSection extends StatelessWidget {
  const AchievementSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _AchievementCard(
          title: 'First Steps',
          description: 'Complete your first practice test',
          icon: Icons.emoji_events_rounded,
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
          ),
          isUnlocked: true,
          progress: 1.0,
        ),
        const SizedBox(height: 12),
        _AchievementCard(
          title: 'Week Warrior',
          description: 'Study for 7 days in a row',
          icon: Icons.local_fire_department_rounded,
          gradient: AppColors.gradientOrangeLight,
          isUnlocked: true,
          progress: 1.0,
        ),
        const SizedBox(height: 12),
        _AchievementCard(
          title: 'Reading Master',
          description: 'Complete 50 reading passages',
          icon: Icons.menu_book_rounded,
          gradient: const LinearGradient(
            colors: [Color(0xFFE53E3E), Color(0xFFFF6B6B)],
          ),
          isUnlocked: false,
          progress: 0.48,
          currentValue: 24,
          targetValue: 50,
        ),
        const SizedBox(height: 12),
        _AchievementCard(
          title: 'Perfect Score',
          description: 'Get a perfect score in any skill',
          icon: Icons.star_rounded,
          gradient: AppColors.gradientPrimary,
          isUnlocked: false,
          progress: 0.85,
        ),
      ],
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final LinearGradient gradient;
  final bool isUnlocked;
  final double progress;
  final int? currentValue;
  final int? targetValue;

  const _AchievementCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.isUnlocked,
    required this.progress,
    this.currentValue,
    this.targetValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isUnlocked
                  ? AppColors.border.withValues(alpha: 0.3)
                  : AppColors.border.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: isUnlocked ? gradient : null,
              color: isUnlocked ? null : AppColors.backgroundSecondary,
              borderRadius: BorderRadius.circular(16),
              boxShadow:
                  isUnlocked
                      ? [
                        BoxShadow(
                          color: gradient.colors.first.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                      : null,
            ),
            child: Icon(
              icon,
              color: isUnlocked ? Colors.white : AppColors.textDisabled,
              size: 28,
            ),
          ),

          const SizedBox(width: 16),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppStyle.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              isUnlocked
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (isUnlocked)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: gradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Unlocked',
                              style: AppStyle.bodySmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppStyle.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (!isUnlocked) ...[
                  const SizedBox(height: 12),
                  // Progress bar
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (currentValue != null && targetValue != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            '$currentValue / $targetValue',
                            style: AppStyle.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: SizedBox(
                          height: 6,
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: AppColors.border.withValues(
                              alpha: 0.3,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              gradient.colors.first,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
