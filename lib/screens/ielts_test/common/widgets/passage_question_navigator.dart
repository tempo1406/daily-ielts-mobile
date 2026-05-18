import 'package:flutter/material.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';

class PassageQuestionNavigator extends StatelessWidget {
  final List<Question> questions;
  final int currentQuestionIndex;
  final List<UserAnswer> userAnswers;
  final Function(int) onQuestionTap;
  final ScrollController scrollController;
  final bool showGlobalOrder; // New parameter to control number display

  const PassageQuestionNavigator({
    super.key,
    required this.questions,
    required this.currentQuestionIndex,
    required this.userAnswers,
    required this.onQuestionTap,
    required this.scrollController,
    this.showGlobalOrder = true, // Default to global order
  });

  bool _hasAnswer(String questionId) {
    return userAnswers.any(
      (answer) => answer.questionId == questionId && answer.answer.isNotEmpty,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        shrinkWrap: true,
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final question = questions[index];
          final isActive = index == currentQuestionIndex;
          final hasAnswer = _hasAnswer(question.id);

          return GestureDetector(
            onTap: () => onQuestionTap(index),
            child: Container(
              width: 35,
              height: 35,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: _getQuestionColor(isActive, hasAnswer),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isActive ? Colors.blue[800]! : Colors.transparent,
                  width: 2,
                ),
                boxShadow:
                    isActive
                        ? [
                          BoxShadow(
                            color: Colors.blue[600]!.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                        : null,
              ),
              child: Center(
                child: Text(
                  showGlobalOrder ? '${question.order}' : '${index + 1}',
                  style: TextStyle(
                    color: _getTextColor(isActive, hasAnswer),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getQuestionColor(bool isActive, bool hasAnswer) {
    if (isActive) {
      return Colors.blue[600]!;
    } else if (hasAnswer) {
      return Colors.green[100]!;
    } else {
      return Colors.grey[200]!;
    }
  }

  Color _getTextColor(bool isActive, bool hasAnswer) {
    if (isActive) {
      return Colors.white;
    } else if (hasAnswer) {
      return Colors.green[700]!;
    } else {
      return Colors.grey[600]!;
    }
  }
}
