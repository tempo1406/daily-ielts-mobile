import 'package:flutter/material.dart';
import 'package:ielts_learning/models/ranking_response_model.dart';
import 'package:ielts_learning/screens/practice/dashboard/widgets/ranking/user_detail_modal.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class PerformerItem extends StatelessWidget {
  final RankingItem rankingItem;
  final bool isLast;

  const PerformerItem({
    super.key,
    required this.rankingItem,
    this.isLast = false,
  });

  Color get _rankColor {
    switch (rankingItem.rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return AppColors.textSecondary;
    }
  }

  IconData get _rankIcon {
    if (rankingItem.rank == 1) {
      return Icons.emoji_events_rounded;
    }
    return Icons.workspace_premium_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => UserDetailModal.show(context, rankingItem),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          border:
              isLast
                  ? null
                  : Border(
                    bottom: BorderSide(
                      color: AppColors.border.withValues(alpha: 0.1),
                      width: 1,
                    ),
                  ),
        ),
        child: Row(
          children: [
            // Rank badge
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _rankColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child:
                    rankingItem.rank <= 3
                        ? Icon(_rankIcon, color: _rankColor, size: 20)
                        : Text(
                          rankingItem.rank.toString(),
                          style: AppStyle.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _rankColor,
                          ),
                        ),
              ),
            ),
            const SizedBox(width: 16),

            // Avatar
            _buildAvatar(),
            const SizedBox(width: 16),

            // Name and email
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rankingItem.fullName,
                    style: AppStyle.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    rankingItem.user.email,
                    style: AppStyle.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Score badge with icon
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _rankColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        rankingItem.rankingScore.toString(),
                        style: AppStyle.bodyMedium.copyWith(
                          color: _rankColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.emoji_events_rounded,
                        color: _rankColor,
                        size: 16,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    if (rankingItem.user.avatar != null &&
        rankingItem.user.avatar!.isNotEmpty) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          image: DecorationImage(
            image: NetworkImage(rankingItem.user.avatar!),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // Default avatar with initials
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: AppColors.gradientBlueLight,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          rankingItem.initials,
          style: AppStyle.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
