import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';
import '../../../../helpers/enums/writing_practice_enum.dart';
import '../../../../models/writing_practice_model.dart';

class ExerciseCardWidget extends StatelessWidget {
  final WritingExercise exercise;
  final VoidCallback onStartExercise;
  final String? taskType;
  final String? chartType;

  const ExerciseCardWidget({
    super.key,
    required this.exercise,
    required this.onStartExercise,
    this.taskType,
    this.chartType,
  });

  Color _getStatusColor() {
    switch (exercise.status) {
      case ExerciseStatus.isNew:
        return AppColors.blue;
      case ExerciseStatus.notStarted:
        return AppColors.info;
      case ExerciseStatus.inProgress:
        return AppColors.warning;
      case ExerciseStatus.completed:
        return AppColors.success;
    }
  }

  LinearGradient _getStatusGradient() {
    switch (exercise.status) {
      case ExerciseStatus.isNew:
        return AppColors.gradientBlueLight;
      case ExerciseStatus.notStarted:
        return const LinearGradient(
          colors: [Color(0xFF65ABCA), Color(0xFF4A90AA)],
        );
      case ExerciseStatus.inProgress:
        return const LinearGradient(
          colors: [Color(0xFFEAC750), Color(0xFFD4B23F)],
        );
      case ExerciseStatus.completed:
        return const LinearGradient(
          colors: [Color(0xFF56BA3F), Color(0xFF479D34)],
        );
    }
  }

  IconData _getTopicIcon() {
    // If chartType is provided (IELTS mode), use chart icons instead of topic icons
    if (chartType != null && chartType!.isNotEmpty) {
      if (chartType!.toLowerCase().contains('pie')) {
        return Icons.pie_chart_rounded;
      } else if (chartType!.toLowerCase().contains('bar')) {
        return Icons.bar_chart_rounded;
      } else if (chartType!.toLowerCase().contains('line')) {
        return Icons.show_chart_rounded;
      } else if (chartType!.toLowerCase().contains('table')) {
        return Icons.table_chart_rounded;
      } else if (chartType!.toLowerCase().contains('mixed')) {
        return Icons.insert_chart_rounded;
      }
      return Icons.assessment_rounded;
    }

    // Otherwise use topic icons (Paragraph Writing mode)
    switch (exercise.topic) {
      case ExerciseTopic.all:
        return Icons.library_books_rounded;
      case ExerciseTopic.schoolEducation:
        return Icons.school_rounded;
      case ExerciseTopic.cultureSociety:
        return Icons.people_rounded;
      case ExerciseTopic.scienceTechnology:
        return Icons.science_rounded;
      case ExerciseTopic.healthMedicine:
        return Icons.health_and_safety_rounded;
      case ExerciseTopic.natureEnvironment:
        return Icons.eco_rounded;
      case ExerciseTopic.transportationTravel:
      case ExerciseTopic.entertainmentLeisure:
        return Icons.flight_rounded;
      case ExerciseTopic.workBusiness:
        return Icons.business_center_rounded;
      case ExerciseTopic.foodDrink:
        return Icons.restaurant_rounded;
      case ExerciseTopic.sportsFitness:
        return Icons.fitness_center_rounded;
      case ExerciseTopic.artsLiterature:
        return Icons.palette_rounded;
      default:
        return Icons.topic_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Title and Status Badge
            _ExerciseCardHeader(
              title: exercise.title,
              status: exercise.status,
              statusColor: _getStatusColor(),
              statusGradient: _getStatusGradient(),
            ),
            const SizedBox(height: 12),

            // Attempts Badge with Icon
            _ExerciseAttemptsBadge(attempts: exercise.attempts),
            const SizedBox(height: 14),

            // Vietnamese Text Preview
            _ExercisePreviewText(text: exercise.vietnameseText),
            const SizedBox(height: 14),

            // Footer: Topic/Type, Time, and Start Button
            _ExerciseCardFooter(
              topic: exercise.topic,
              topicIcon: _getTopicIcon(),
              createdAt: exercise.createdAt,
              onStartExercise: onStartExercise,
              chartType: chartType,
              taskType: taskType,
            ),
          ],
        ),
      ),
    );
  }
}

/// Exercise Card Header - Title and Status Badge
class _ExerciseCardHeader extends StatelessWidget {
  final String title;
  final ExerciseStatus status;
  final Color statusColor;
  final LinearGradient statusGradient;

  const _ExerciseCardHeader({
    required this.title,
    required this.status,
    required this.statusColor,
    required this.statusGradient,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppStyle.subHeadingMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: statusGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: statusColor.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            status.displayName,
            style: AppStyle.bodySmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

/// Exercise Attempts Badge - Shows number of attempts
class _ExerciseAttemptsBadge extends StatelessWidget {
  final int attempts;

  const _ExerciseAttemptsBadge({required this.attempts});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.success.withOpacity(0.1),
            AppColors.success.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.refresh_rounded, size: 16, color: AppColors.success),
          const SizedBox(width: 6),
          Text(
            'Attempt: $attempts',
            style: AppStyle.bodySmall.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Exercise Preview Text - Vietnamese text preview
class _ExercisePreviewText extends StatelessWidget {
  final String text;

  const _ExercisePreviewText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: AppStyle.bodyMedium.copyWith(
          color: AppColors.textSecondary,
          height: 1.5,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Exercise Card Footer - Topic/Type, Time and Start Button
class _ExerciseCardFooter extends StatelessWidget {
  final ExerciseTopic topic;
  final IconData topicIcon;
  final String createdAt;
  final VoidCallback onStartExercise;
  final String? chartType; 
  final String? taskType; 

  const _ExerciseCardFooter({
    required this.topic,
    required this.topicIcon,
    required this.createdAt,
    required this.onStartExercise,
    this.chartType,
    this.taskType,
  });

  String get _displayLabel {
    // If chartType is provided (IELTS Task 1 mode), display it instead of topic
    if (chartType != null && chartType!.isNotEmpty) {
      return chartType!;
    }
    // For Paragraph Writing and IELTS Task 2, display topic
    return topic.displayName;
  }

  bool get _shouldShowTopic {
    if (taskType == 'Task 2') {
      return false; 
    }
    return true; 
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left side: Topic and Time with smart wrapping
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Topic Badge - only show if _shouldShowTopic is true
              if (_shouldShowTopic)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(topicIcon, size: 16, color: AppColors.orange),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          _displayLabel,
                          style: AppStyle.bodySmall.copyWith(
                            color: AppColors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              // Time with icon - wraps intelligently on same line if space, or next line
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 13,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      createdAt,
                      style: AppStyle.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Right side: Start Button (fixed position)
        Container(
          decoration: BoxDecoration(
            gradient: AppColors.gradientOrangeLight,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppColors.orange.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onStartExercise,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Start',
                      style: AppStyle.bodyMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
