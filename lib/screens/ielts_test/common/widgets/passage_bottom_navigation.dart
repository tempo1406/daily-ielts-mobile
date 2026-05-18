import 'package:flutter/material.dart';

class PassageBottomNavigation extends StatelessWidget {
  final double height;
  final int currentQuestionIndex;
  final int totalQuestions;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onSubmit;

  const PassageBottomNavigation({
    super.key,
    this.height = 80,
    required this.currentQuestionIndex,
    required this.totalQuestions,
    this.onPrevious,
    this.onNext,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final isFirstQuestion = currentQuestionIndex == 0;
    final isLastQuestion = currentQuestionIndex == totalQuestions - 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey[300]!,
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: height * 0.5,
          child: Row(
            children: [
              // Previous Button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isFirstQuestion ? null : onPrevious,
                  icon: const Icon(Icons.chevron_left),
                  label: const Text('Previous'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[100],
                    foregroundColor:
                        isFirstQuestion ? Colors.grey[400] : Colors.grey[700],
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Submit/Next Button
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: isLastQuestion ? onSubmit : onNext,
                  icon: Icon(
                    isLastQuestion ? Icons.check : Icons.chevron_right,
                  ),
                  label: Text(isLastQuestion ? 'Submit Test' : 'Next'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isLastQuestion ? Colors.green[600] : Colors.blue[600],
                    foregroundColor: Colors.white,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
