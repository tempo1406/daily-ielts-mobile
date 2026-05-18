import 'package:flutter/material.dart';
import 'package:ielts_learning/models/listening_practice_model.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class QuestionNumberList extends StatelessWidget {
  final int currentIndex;
  final List<QuestionPracticeListening> questions;
  final bool Function(int) isAnswerCorrect;
  final Map<int, bool> checkedQuestions;
  final Function(int) onQuestionTap;

  const QuestionNumberList({
    super.key,
    required this.currentIndex,
    required this.questions,
    required this.isAnswerCorrect,
    required this.checkedQuestions,
    required this.onQuestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final isCurrentQuestion = index == currentIndex;
          final isChecked = checkedQuestions[questions[index].id] ?? false;
          final isAnswered = questions[index].isAnswered || isChecked;
          final isCorrect = isAnswered ? isAnswerCorrect(index) : false;

          return GestureDetector(
            onTap: () => onQuestionTap(index),
            child: _QuestionNumberItem(
              questionNumber: index + 1,
              isCurrentQuestion: isCurrentQuestion,
              isAnswered: isChecked,
              isCorrect: isCorrect,
            ),
          );
        },
      ),
    );
  }
}

class _QuestionNumberItem extends StatelessWidget {
  final int questionNumber;
  final bool isCurrentQuestion;
  final bool isAnswered;
  final bool isCorrect;

  const _QuestionNumberItem({
    required this.questionNumber,
    required this.isCurrentQuestion,
    required this.isAnswered,
    required this.isCorrect,
  });

  Color _getBackgroundColor(BuildContext context) {
    if (isCurrentQuestion) {
      return Theme.of(context).primaryColor;
    }
    if (isAnswered) {
      return isCorrect
          ? AppColors.green.withOpacity(0.2)
          : AppColors.red.withOpacity(0.2);
    }
    return Colors.grey.shade100;
  }

  Color _getBorderColor(BuildContext context) {
    if (isCurrentQuestion) {
      return Theme.of(context).primaryColor;
    }
    if (isAnswered) {
      return isCorrect
          ? AppColors.green.withOpacity(0.2)
          : AppColors.red.withOpacity(0.2);
    }
    return Colors.grey.shade300;
  }

  Color _getTextColor(BuildContext context) {
    if (isCurrentQuestion) {
      return Colors.white;
    }
    if (isAnswered) {
      return isCorrect ? AppColors.green : AppColors.red;
    }
    return Colors.grey.shade700;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: _getBackgroundColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getBorderColor(context), width: 2),
        boxShadow:
            isCurrentQuestion
                ? [
                  BoxShadow(
                    color: Theme.of(context).primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
                : null,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$questionNumber',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _getTextColor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
