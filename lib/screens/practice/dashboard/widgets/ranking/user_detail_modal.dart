import 'package:flutter/material.dart';
import 'package:ielts_learning/models/ranking_response_model.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class UserDetailModal extends StatelessWidget {
  final RankingItem rankingItem;

  const UserDetailModal({super.key, required this.rankingItem});

  static void show(BuildContext context, RankingItem rankingItem) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => UserDetailModal(rankingItem: rankingItem),
    );
  }

  Color get _rankColor {
    switch (rankingItem.rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return AppColors.primary;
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
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Scrollable content
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Header with avatar and basic info
                    Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Avatar
                  _buildAvatar(),
                  const SizedBox(height: 16),

                  // Name
                  Text(
                    rankingItem.fullName,
                    style: AppStyle.headingMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),

                  // Email
                  Text(
                    rankingItem.user.email,
                    style: AppStyle.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Rank badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _rankColor.withValues(alpha: 0.2),
                          _rankColor.withValues(alpha: 0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _rankColor.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_rankIcon, color: _rankColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Rank #${rankingItem.rank}',
                          style: AppStyle.bodyLarge.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _rankColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
                    ),

                    // Divider
                    Divider(
                      height: 1,
                      color: AppColors.border.withValues(alpha: 0.1),
                    ),

                    // Scores section
                    Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Practice Scores',
                    style: AppStyle.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Score items
                  _buildScoreItem(
                    icon: Icons.headphones_rounded,
                    label: 'Listening',
                    score: rankingItem.practiceListeningScore,
                    color: AppColors.blue,
                  ),
                  const SizedBox(height: 12),
                  _buildScoreItem(
                    icon: Icons.menu_book_rounded,
                    label: 'Reading',
                    score: rankingItem.practiceReadingScore,
                    color: AppColors.green,
                  ),
                  const SizedBox(height: 12),
                  _buildScoreItem(
                    icon: Icons.edit_rounded,
                    label: 'Writing',
                    score: rankingItem.practiceWritingScore,
                    color: AppColors.orange,
                  ),
                  const SizedBox(height: 12),
                  _buildScoreItem(
                    icon: Icons.mic_rounded,
                    label: 'Speaking',
                    score: rankingItem.practiceSpeakingScore,
                    color: AppColors.purple,
                  ),
                  const SizedBox(height: 16),

                  // Divider
                  Divider(
                    height: 1,
                    color: AppColors.border.withValues(alpha: 0.1),
                  ),
                  const SizedBox(height: 16),

                  // Total scores
                  _buildTotalScoreItem(
                    label: 'Total Practice Score',
                    score: rankingItem.totalPracticeScore,
                    icon: Icons.stars_rounded,
                  ),
                  const SizedBox(height: 12),
                  _buildTotalScoreItem(
                    label: 'Ranking Score',
                    score: rankingItem.rankingScore,
                    icon: Icons.emoji_events_rounded,
                    isHighlighted: true,
                  ),
                    ],
                  ),
                    ),

                    // Close button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Close'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: _rankColor.withValues(alpha: 0.3),
            width: 3,
          ),
          image: DecorationImage(
            image: NetworkImage(rankingItem.user.avatar!),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // Default avatar with initials
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.gradientBlueLight,
        border: Border.all(color: _rankColor.withValues(alpha: 0.3), width: 3),
      ),
      child: Center(
        child: Text(
          rankingItem.initials,
          style: AppStyle.headingLarge.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildScoreItem({
    required IconData icon,
    required String label,
    required int score,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppStyle.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            score.toString(),
            style: AppStyle.bodyLarge.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalScoreItem({
    required String label,
    required int score,
    required IconData icon,
    bool isHighlighted = false,
  }) {
    final color = isHighlighted ? _rankColor : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient:
            isHighlighted
                ? LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.15),
                    color.withValues(alpha: 0.05),
                  ],
                )
                : null,
        color: isHighlighted ? null : color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: isHighlighted ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppStyle.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            score.toString(),
            style: AppStyle.headingMedium.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
