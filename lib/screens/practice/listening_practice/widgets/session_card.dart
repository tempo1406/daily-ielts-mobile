import 'package:flutter/material.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:ielts_learning/screens/practice/listening_practice/widgets/lesson_item.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class SessionCard extends StatefulWidget {
  final SessionListeningPractice session;
  final bool isExpanded;
  final VoidCallback onTap;
  final Function(LessonListeningPractice) onLessonTap;
  final bool showSelection;
  final Set<int>? selectedLessons;
  final Function(int)? onLessonSelectionChanged;
  final bool showProgress;
  final bool hideQuestionCount;

  const SessionCard({
    super.key,
    required this.session,
    required this.isExpanded,
    required this.onTap,
    required this.onLessonTap,
    this.showSelection = false,
    this.selectedLessons,
    this.onLessonSelectionChanged,
    this.showProgress = true,
    this.hideQuestionCount = false,
  });

  @override
  State<SessionCard> createState() => _SessionCardState();
}

class _SessionCardState extends State<SessionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void didUpdateWidget(SessionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (widget.isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSessionHeader(),
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: _buildLessonsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionHeader() {
    final completedLessons =
        widget.session.lessonsListening
            .where((lesson) => lesson.progressLesson >= 100)
            .length;
    final totalLessons = widget.session.lessonsListening.length;
    final sessionProgress = widget.session.progressSession;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Icon Badge
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.blueLight,
                        AppColors.blueLight.withOpacity(0.7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.headphones_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),

                // Title and Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.session.title,
                        style: AppStyle.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.library_books_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$totalLessons lessons',
                            style: AppStyle.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (widget.showProgress && completedLessons > 0) ...[
                            const SizedBox(width: 12),
                            Icon(
                              Icons.check_circle,
                              size: 14,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$completedLessons completed',
                              style: AppStyle.bodySmall.copyWith(
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // Expand Icon
                AnimatedRotation(
                  turns: widget.isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textPrimary,
                    size: 24,
                  ),
                ),
              ],
            ),

            // Progress Bar
            if (widget.showProgress && sessionProgress > 0) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: sessionProgress / 100,
                  backgroundColor: AppColors.border.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    sessionProgress >= 100
                        ? AppColors.success
                        : AppColors.primary,
                  ),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${sessionProgress.toInt()}% complete',
                style: AppStyle.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLessonsList() {
    return Column(
      children:
          widget.session.lessonsListening
              .map(
                (lesson) => LessonItem(
                  lesson: lesson,
                  onTap: () {
                    if (widget.showSelection &&
                        widget.onLessonSelectionChanged != null) {
                      widget.onLessonSelectionChanged!(lesson.id);
                    } else {
                      widget.onLessonTap(lesson);
                    }
                  },
                  showSelection: widget.showSelection,
                  isSelected: widget.selectedLessons?.contains(lesson.id),
                  showProgress: widget.showProgress,
                  hideQuestionCount: widget.hideQuestionCount,
                ),
              )
              .toList(),
    );
  }
}
