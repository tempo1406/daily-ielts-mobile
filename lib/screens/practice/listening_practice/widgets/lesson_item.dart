import 'package:flutter/material.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class LessonItem extends StatefulWidget {
  final LessonListeningPractice lesson;
  final VoidCallback onTap;
  final bool? isSelected;
  final bool showSelection;
  final bool showProgress;
  final bool hideQuestionCount;

  const LessonItem({
    super.key,
    required this.lesson,
    required this.onTap,
    this.isSelected,
    this.showSelection = false,
    this.showProgress = true,
    this.hideQuestionCount = false,
  });

  @override
  State<LessonItem> createState() => _LessonItemState();
}

class _LessonItemState extends State<LessonItem> {
  @override
  Widget build(BuildContext context) {
    final lessonDetail = widget.lesson.lessonDetailListening;
    final hasVideo = lessonDetail.isVideo;
    final questionCount = lessonDetail.questionsListening.length;
    final progress = widget.lesson.progressLesson;
    final isCompleted = progress >= 100;

    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              widget.isSelected == true
                  ? AppColors.primary.withOpacity(0.5)
                  : AppColors.border.withOpacity(0.2),
          width: widget.isSelected == true ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Leading: Selection or Status Indicator
                if (widget.showSelection)
                  _buildSelectionIndicator()
                else
                  _buildStatusIcon(widget.showProgress ? isCompleted : false),
                const SizedBox(width: 12),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        widget.lesson.title,
                        style: AppStyle.bodyLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Metadata Row
                      Row(
                        children: [
                          if (hasVideo) ...[
                            _buildMetadataChip(
                              icon: Icons.video_library_rounded,
                              label: 'Video',
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (questionCount > 0 && !widget.hideQuestionCount)
                            _buildMetadataChip(
                              icon: Icons.quiz_rounded,
                              label: '$questionCount questions',
                              color: AppColors.blue,
                            ),
                        ],
                      ),

                      // Progress Bar
                      if (widget.showProgress && progress > 0 && !isCompleted) ...[
                        const SizedBox(height: 8),
                        _buildProgressBar(progress),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Trailing: Progress Badge or Arrow
                if (widget.showProgress && isCompleted)
                  _buildCompletedBadge()
                else if (widget.showProgress && progress > 0)
                  _buildProgressBadge(progress)
                else
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon(bool isCompleted) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color:
            isCompleted
                ? AppColors.success.withOpacity(0.1)
                : AppColors.blueLight.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        isCompleted ? Icons.check_circle_rounded : Icons.play_circle_outline,
        color: isCompleted ? AppColors.success : AppColors.blueLight,
        size: 24,
      ),
    );
  }

  Widget _buildMetadataChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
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
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(double progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress',
              style: AppStyle.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              '${progress.toInt()}%',
              style: AppStyle.labelSmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress / 100,
            backgroundColor: AppColors.border.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBadge(double progress) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '${progress.toInt()}%',
        style: AppStyle.labelSmall.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCompletedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 16, color: AppColors.success),
          const SizedBox(width: 4),
          Text(
            'Done',
            style: AppStyle.labelSmall.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionIndicator() {
    final isSelected = widget.isSelected == true;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isSelected
                  ? AppColors.primary
                  : AppColors.textSecondary.withOpacity(0.3),
          width: 2,
        ),
      ),
      child:
          isSelected
              ? const Icon(Icons.check, color: Colors.white, size: 16)
              : null,
    );
  }
}
