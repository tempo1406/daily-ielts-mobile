import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class ExerciseStatsBar extends StatelessWidget {
  final int currentIndex;
  final int totalSentences;
  final int credits;
  final int points;
  final double progress;

  const ExerciseStatsBar({
    super.key,
    required this.currentIndex,
    required this.totalSentences,
    required this.credits,
    required this.points,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // Stats row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // Progress text
                Expanded(
                  child: Text(
                    'Progress: ${currentIndex + 1}/$totalSentences sentences',
                    style: AppStyle.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                // Credits badge
                _StatsBadge(
                  icon: '💰',
                  value: credits.toString(),
                  color: AppColors.warning,
                ),
                const SizedBox(width: 8),
                // Points badge
                _StatsBadge(
                  icon: '⭐',
                  value: points.toString(),
                  color: AppColors.orange,
                ),
              ],
            ),
          ),
          // Progress bar
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.border.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.orange),
            minHeight: 4,
          ),
        ],
      ),
    );
  }
}

/// Stats Badge - Displays icon and value with gradient background
class _StatsBadge extends StatelessWidget {
  final String icon;
  final String value;
  final Color color;

  const _StatsBadge({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.15), color.withOpacity(0.08)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            value,
            style: AppStyle.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
