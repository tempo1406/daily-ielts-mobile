import 'package:flutter/material.dart';
import 'package:ielts_learning/models/writing_practice_model.dart';
import 'package:ielts_learning/screens/practice/writing_practice/widgets/feedback_panel.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class FeedbackSectionWidget extends StatelessWidget {
  final SentenceFeedback? feedback;
  final bool isSubmitted;
  final VoidCallback? onNextSentence;
  final Color accentColor;
  final String? emptyStateMessage;
  final String? emptyStateTitle;

  const FeedbackSectionWidget({
    super.key,
    required this.feedback,
    required this.isSubmitted,
    this.onNextSentence,
    this.accentColor = const Color(0xFFF9B208),
    this.emptyStateMessage,
    this.emptyStateTitle,
  });

  @override
  Widget build(BuildContext context) {
    if (!isSubmitted || feedback == null) {
      return _buildEmptyState();
    }

    return FeedbackPanel(feedback: feedback!, onNextSentence: onNextSentence);
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            emptyStateTitle ?? 'Feedback',
            style: AppStyle.subHeadingMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E5E5)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: accentColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    emptyStateMessage ??
                        'Click Submit to get feedback from AI. The system will review your translation and point out its strengths and areas for improvement.',
                    style: AppStyle.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
