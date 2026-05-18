import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ielts_learning/helpers/enums/app_router.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'info_chip_widget.dart';
import 'progress_bar_widget.dart';

class CategoryCardWidget extends StatelessWidget {
  final CategoryPracticeListening category;

  const CategoryCardWidget({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    // Get category color based on level
    Color categoryColor = _getCategoryColor(category.level);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: categoryColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            context.pushNamed(
              AppRouter.listeningPracticeSessions.name,
              pathParameters: {'categoryId': category.id.toString()},
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Icon container with image or fallback icon
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            categoryColor,
                            categoryColor.withOpacity(0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: categoryColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child:
                          category.imageUrl.isNotEmpty
                              ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.network(
                                  category.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      Icons.headphones_rounded,
                                      color: Colors.white,
                                      size: 32,
                                    );
                                  },
                                ),
                              )
                              : Icon(
                                Icons.headphones_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                    ),

                    const SizedBox(width: 16),

                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.title.replaceAll('-', ' ').toUpperCase(),
                            style: AppStyle.subHeadingMedium.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              _buildLevelBadge(category.level, categoryColor),
                              const SizedBox(width: 12),
                              InfoChipWidget(
                                icon: Icons.library_books_rounded,
                                text: '${category.totalLessons} lessons',
                                color: AppColors.blue,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Arrow icon
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.textSecondary,
                      size: 16,
                    ),
                  ],
                ),

                // Progress bar
                if (category.progressCategory > 0) ...[
                  const SizedBox(height: 16),
                  ProgressBarWidget(
                    progressPercentage: category.progressCategory / 100,
                    progressText:
                        '${category.progressCategory.toInt()}% Complete',
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelBadge(String level, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.signal_cellular_alt, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            level,
            style: AppStyle.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String level) {
    final levelLower = level.toLowerCase();
    if (levelLower.contains('beginner') || levelLower.contains('easy')) {
      return AppColors.green;
    } else if (levelLower.contains('intermediate') ||
        levelLower.contains('medium')) {
      return AppColors.orange;
    } else if (levelLower.contains('advanced') || levelLower.contains('hard')) {
      return AppColors.red;
    }
    return AppColors.blueLight;
  }
}
