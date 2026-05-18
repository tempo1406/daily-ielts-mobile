import 'package:flutter/material.dart';
import '../../../../helpers/constants/writing_practice_constant.dart';
import '../../../../models/writing_practice_model.dart';
import 'highlighted_feedback_widget.dart';
import 'suggestion_sentence_widget.dart';

class FeedbackPanel extends StatelessWidget {
  final SentenceFeedback feedback;
  final VoidCallback? onNextSentence;

  const FeedbackPanel({super.key, required this.feedback, this.onNextSentence});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: WritingBorderRadius.large,
        boxShadow: WritingShadows.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text('Feedback', style: WritingTextStyles.heading2),
          const SizedBox(height: 16),

          // Accuracy
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getAccuracyColor(
                    feedback.accuracy / 100,
                  ).withOpacity(0.1),
                  borderRadius: WritingBorderRadius.medium,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: _getAccuracyColor(feedback.accuracy / 100),
                  size: 32,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Accuracy', style: WritingTextStyles.bodySmall),
                  Text(
                    '${feedback.accuracy.toStringAsFixed(2)}%',
                    style: WritingTextStyles.heading2.copyWith(
                      color: _getAccuracyColor(feedback.accuracy / 100),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Status badge
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color:
                  feedback.isCorrect
                      ? WritingColors.success.withOpacity(0.1)
                      : WritingColors.warning.withOpacity(0.1),
              borderRadius: WritingBorderRadius.medium,
              border: Border.all(
                color:
                    feedback.isCorrect
                        ? WritingColors.success.withOpacity(0.3)
                        : WritingColors.warning.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  feedback.isCorrect ? Icons.check_circle : Icons.info_outline,
                  color:
                      feedback.isCorrect
                          ? WritingColors.success
                          : WritingColors.warning,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    feedback.isCorrect
                        ? 'Perfect! Great job! 🎉'
                        : "Good try! Keep getting better 💪",
                    style: WritingTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color:
                          feedback.isCorrect
                              ? WritingColors.success
                              : WritingColors.warning,
                    ),
                  ),
                ),
                if (feedback.isCorrect)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: WritingColors.success,
                      borderRadius: WritingBorderRadius.small,
                    ),
                    child: Text(
                      '+10',
                      style: WritingTextStyles.bodyMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Corrected/Suggested Sentence (with formatting)
          if (feedback.isCorrect &&
              feedback.correctedSentence != null &&
              feedback.correctedSentence!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: WritingBorderRadius.medium,
                border: Border.all(
                  color: WritingColors.success.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: WritingColors.success,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Corrected Sentence',
                        style: WritingTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: WritingColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SuggestionSentenceWidget(
                    suggestionSentence: feedback.correctedSentence!,
                  ),
                ],
              ),
            ),
          ] else if (!feedback.isCorrect &&
              feedback.suggestionSentence != null &&
              feedback.suggestionSentence!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF9E6),
                borderRadius: WritingBorderRadius.medium,
                border: Border.all(
                  color: const Color(0xFFFFEB3B).withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEB3B),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.lightbulb,
                          color: Colors.black87,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Suggested Sentence',
                        style: WritingTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SuggestionSentenceWidget(
                    suggestionSentence: feedback.suggestionSentence!,
                  ),
                ],
              ),
            ),
          ],

          // Error corrections (if wrong)
          if (!feedback.isCorrect &&
              feedback.suggestions != null &&
              feedback.suggestions!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: WritingColors.error,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Errors Found',
                  style: WritingTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: WritingColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...feedback.suggestions!.map((suggestion) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: WritingBorderRadius.medium,
                    border: Border.all(
                      color: WritingColors.error.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Error type badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getErrorTypeColor(
                            suggestion.type,
                          ).withOpacity(0.15),
                          borderRadius: WritingBorderRadius.small,
                        ),
                        child: Text(
                          _getErrorTypeLabel(suggestion.type),
                          style: WritingTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _getErrorTypeColor(suggestion.type),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Wrong → Correct
                      Row(
                        children: [
                          // Wrong word
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: WritingColors.error.withOpacity(0.1),
                                borderRadius: WritingBorderRadius.small,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Wrong:',
                                    style: WritingTextStyles.bodySmall.copyWith(
                                      color: WritingColors.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    suggestion.wrongWord,
                                    style: WritingTextStyles.bodyMedium
                                        .copyWith(
                                          decoration:
                                              TextDecoration.lineThrough,
                                          color: WritingColors.error,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(
                              Icons.arrow_forward,
                              color: WritingColors.textSecondary,
                              size: 20,
                            ),
                          ),
                          // Correct word
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: WritingColors.success.withOpacity(0.1),
                                borderRadius: WritingBorderRadius.small,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Correct:',
                                    style: WritingTextStyles.bodySmall.copyWith(
                                      color: WritingColors.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    suggestion.correctWord,
                                    style: WritingTextStyles.bodyMedium
                                        .copyWith(
                                          color: WritingColors.success,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Explanation with highlighted words
                      if (suggestion.explanation != null &&
                          suggestion.explanation!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: WritingColors.containerBg,
                            borderRadius: WritingBorderRadius.small,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.lightbulb_outline,
                                color: WritingColors.warning,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: HighlightedFeedbackWidget(
                                  feedbackText: suggestion.explanation!,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],

          // Overall Feedback (AI comment)
          if (feedback.message != null && feedback.message!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: WritingColors.accent.withOpacity(0.05),
                borderRadius: WritingBorderRadius.medium,
                border: Border.all(
                  color: WritingColors.accent.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: WritingColors.accent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.psychology,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'AI Feedback',
                        style: WritingTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: WritingColors.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  HighlightedFeedbackWidget(feedbackText: feedback.message!),
                ],
              ),
            ),
          ],

          // Next Sentence Button (only show if correct answer and callback provided)
          if (feedback.isCorrect && onNextSentence != null) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onNextSentence,
                style: ElevatedButton.styleFrom(
                  backgroundColor: WritingColors.success,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: WritingBorderRadius.medium,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Next Sentence',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getAccuracyColor(double accuracy) {
    if (accuracy >= 0.8) {
      return WritingColors.success;
    } else if (accuracy >= 0.6) {
      return WritingColors.warning;
    } else {
      return WritingColors.error;
    }
  }

  Color _getErrorTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'grammar':
        return WritingColors.error;
      case 'vocabulary':
        return WritingColors.warning;
      case 'spelling':
        return const Color(0xFFE91E63); // Pink
      case 'punctuation':
        return const Color(0xFF9C27B0); // Purple
      default:
        return WritingColors.textSecondary;
    }
  }

  String _getErrorTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'grammar':
        return '📝 Grammar Error';
      case 'vocabulary':
        return '📚 Vocabulary';
      case 'spelling':
        return '✏️ Spelling';
      case 'punctuation':
        return '❗ Punctuation';
      default:
        return '⚠️ ${type[0].toUpperCase()}${type.substring(1)}';
    }
  }
}
