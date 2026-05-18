import 'package:flutter/material.dart';
import 'package:ielts_learning/models/enums/practice_listening_type.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

/// Widget to display question type badge (FREE/PREMIUM)
class QuestionTypeBadge extends StatelessWidget {
  final QuestionListeningType? contentType;
  final bool isCompact;

  const QuestionTypeBadge({
    super.key,
    this.contentType,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (contentType == null || contentType == QuestionListeningType.unknown) {
      return const SizedBox.shrink();
    }

    final isPremium = contentType == QuestionListeningType.premium;
    final color = isPremium ? AppColors.blue : AppColors.green;
    final icon = isPremium ? Icons.workspace_premium : Icons.lock_open;
    final label = isPremium ? 'PREMIUM' : 'FREE';

    if (isCompact) {
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 14, color: color),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppStyle.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
