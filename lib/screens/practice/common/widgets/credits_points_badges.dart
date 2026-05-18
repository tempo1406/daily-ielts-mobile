import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';


class CreditsPointsBadges extends StatelessWidget {
  final int credits;
  final int points;
  final Color? creditsColor;
  final Color? pointsColor;

  const CreditsPointsBadges({
    super.key,
    required this.credits,
    required this.points,
    this.creditsColor,
    this.pointsColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _StatBadge(
          icon: '💰',
          label: '$credits credits',
          color: creditsColor ?? const Color(0xFFF9B208),
        ),
        const SizedBox(width: 12),
        _StatBadge(
          icon: '⭐',
          label: '$points points',
          color: pointsColor ?? AppColors.blue,
        ),
      ],
    );
  }
}

/// Individual Stat Badge
class _StatBadge extends StatelessWidget {
  final String icon;
  final String label;
  final Color color;

  const _StatBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppStyle.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
