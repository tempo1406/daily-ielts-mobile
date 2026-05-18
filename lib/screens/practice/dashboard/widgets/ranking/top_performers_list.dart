import 'package:flutter/material.dart';
import 'package:ielts_learning/models/ranking_response_model.dart';
import 'package:ielts_learning/screens/practice/dashboard/widgets/ranking/performer_item.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class TopPerformersList extends StatelessWidget {
  final List<RankingItem> rankings;

  const TopPerformersList({super.key, required this.rankings});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.orange,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Leaderboard',
                        style: AppStyle.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Top performers this month',
                        style: AppStyle.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Performers list
          if (rankings.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No rankings available',
                style: AppStyle.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            ...rankings.asMap().entries.map((entry) {
              final index = entry.key;
              final ranking = entry.value;
              final isLast = index == rankings.length - 1;

              return PerformerItem(rankingItem: ranking, isLast: isLast);
            }),
        ],
      ),
    );
  }
}
