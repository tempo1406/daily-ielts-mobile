import 'package:flutter/material.dart';
import '../../../../helpers/constants/writing_practice_constant.dart';

class AchievementCards extends StatelessWidget {
  final int dayStreak;

  const AchievementCards({super.key, required this.dayStreak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: WritingBorderRadius.large,
        boxShadow: WritingShadows.light,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Today\'s Achievements', style: WritingTextStyles.heading3),
          const SizedBox(height: 16),
          Row(
            children: [
              // Day Streak Card
              Expanded(
                child: _AchievementCard(
                  icon: '🔥',
                  title: '$dayStreak Day Streak',
                  backgroundColor: WritingColors.accent.withOpacity(0.1),
                  iconBackgroundColor: WritingColors.accent.withOpacity(0.2),
                ),
              ),
              const SizedBox(width: 12),
              // Bright Mind Card
              const Expanded(
                child: _AchievementCard(
                  icon: '💡',
                  title: 'Bright Mind',
                  backgroundColor: Color(0xFFE7F3FF),
                  iconBackgroundColor: Color(0xFF2196F3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Achievement Card Widget
class _AchievementCard extends StatelessWidget {
  final String icon;
  final String title;
  final Color backgroundColor;
  final Color iconBackgroundColor;

  const _AchievementCard({
    required this.icon,
    required this.title,
    required this.backgroundColor,
    required this.iconBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: WritingBorderRadius.medium,
      ),
      child: Column(
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(height: 8),
          // Title
          Text(
            title,
            style: WritingTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
