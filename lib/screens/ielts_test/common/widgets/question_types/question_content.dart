import 'package:flutter/material.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';
import 'package:ielts_learning/models/enums/question_type.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/question_types/short_answer_question.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/question_types/multiple_choice_question.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/question_image_widget.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/question_table_widget.dart';
import 'package:ielts_learning/utils/func/questionContext.dart';

class QuestionContent extends StatelessWidget {
  final Question question;
  final int questionNumber;
  final String userAnswer;
  final Function(String) onAnswerChanged;
  final List<Question>? allQuestions;
  final int? currentQuestionIndex;

  const QuestionContent({
    super.key,
    required this.question,
    required this.questionNumber,
    required this.userAnswer,
    required this.onAnswerChanged,
    this.allQuestions,
    this.currentQuestionIndex,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.blue[600],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      '${question.order}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Question ${question.order}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Section ${question.section}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${question.points} point${question.points > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Images (if available)
          QuestionImageWidget(images: question.content.images),
          if (question.content.images.isNotEmpty) const SizedBox(height: 20),

          // Context Left (Instructions/Context) - Show only at first question of each section for Reading
          if (_shouldShowContextLeft()) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Text(
                question.content.context_left,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Tables (if available)
          QuestionTableWidget(tables: question.content.tables),
          if (question.content.tables.isNotEmpty) const SizedBox(height: 20),

          // Context Right (Additional Instructions) - Show only once per question group
          if (_shouldShowContextRight()) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Text(
                question.content.context_right,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.orange[800],
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Question Content Based on Type
          _buildQuestionWidget(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// Determines if context_right should be shown for current question
  bool _shouldShowContextRight() {
    if (question.content.context_right.trim().isEmpty) {
      return false;
    }

    if (allQuestions == null || currentQuestionIndex == null) {
      return true;
    }

    return QuestionContext.shouldShowContextRight(
      questions: allQuestions!,
      currentIndex: currentQuestionIndex!,
    );
  }

  /// Determines if context_left should be shown for current question
  bool _shouldShowContextLeft() {
    if (question.content.context_left.trim().isEmpty) {
      return false;
    }

    if (allQuestions == null || currentQuestionIndex == null) {
      return true;
    }

    return QuestionContext.shouldShowContextLeft(
      questions: allQuestions!,
      currentIndex: currentQuestionIndex!,
    );
  }

  Widget _buildQuestionWidget() {
    switch (question.questionType) {
      case QuestionType.shortAnswer:
        return ShortAnswerQuestion(
          question: question,
          userAnswer: userAnswer,
          onAnswerChanged: onAnswerChanged,
        );
      case QuestionType.multipleChoice:
        return MultipleChoiceQuestion(
          question: question,
          userAnswer: userAnswer,
          onAnswerChanged: onAnswerChanged,
        );
      default:
        return ShortAnswerQuestion(
          question: question,
          userAnswer: userAnswer,
          onAnswerChanged: onAnswerChanged,
        );
    }
  }
}
