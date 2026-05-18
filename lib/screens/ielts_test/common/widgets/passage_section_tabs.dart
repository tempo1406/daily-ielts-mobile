import 'package:flutter/material.dart';
import 'package:ielts_learning/models/ielts_test_detail_model.dart';

class PassageSectionTabs extends StatelessWidget {
  final List<int> sections;
  final int currentSection;
  final List<Question> questions;
  final List<UserAnswer> userAnswers;
  final Function(int) onSectionChanged;

  // Custom colors
  final Color? activeBackgroundColor;
  final Color? inactiveBackgroundColor;
  final Color? activeBorderColor;
  final Color? inactiveBorderColor;
  final Color? activeTextColor;
  final Color? inactiveTextColor;
  final Color? activeProgressColor;
  final Color? inactiveProgressColor;
  final Color? activeProgressBackgroundColor;
  final Color? inactiveProgressBackgroundColor;

  const PassageSectionTabs({
    super.key,
    required this.sections,
    required this.currentSection,
    required this.questions,
    required this.userAnswers,
    required this.onSectionChanged,
    this.activeBackgroundColor,
    this.inactiveBackgroundColor,
    this.activeBorderColor,
    this.inactiveBorderColor,
    this.activeTextColor,
    this.inactiveTextColor,
    this.activeProgressColor,
    this.inactiveProgressColor,
    this.activeProgressBackgroundColor,
    this.inactiveProgressBackgroundColor,
  });

  int _getAnsweredCountForSection(int section) {
    final sectionQuestions = questions.where((q) => q.section == section);
    int answered = 0;
    for (final question in sectionQuestions) {
      if (userAnswers.any(
        (answer) =>
            answer.questionId == question.id && answer.answer.isNotEmpty,
      )) {
        answered++;
      }
    }
    return answered;
  }

  int _getTotalQuestionsForSection(int section) {
    return questions.where((q) => q.section == section).length;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children:
            sections.map((section) {
              final isActive = section == currentSection;
              final answered = _getAnsweredCountForSection(section);
              final total = _getTotalQuestionsForSection(section);

              return Expanded(
                child: GestureDetector(
                  onTap: () => onSectionChanged(section),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color:
                          isActive
                              ? activeBackgroundColor ?? Colors.blue[600]
                              : inactiveBackgroundColor ?? Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color:
                            isActive
                                ? activeBorderColor ?? Colors.blue[600]!
                                : inactiveBorderColor ?? Colors.grey[300]!,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Section $section',
                          style: TextStyle(
                            color:
                                isActive
                                    ? activeTextColor ?? Colors.white
                                    : inactiveTextColor ?? Colors.grey[700],
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$answered/$total',
                          style: TextStyle(
                            color:
                                isActive
                                    ? (activeTextColor ?? Colors.white)
                                        .withOpacity(0.7)
                                    : (inactiveTextColor ?? Colors.grey[600]!),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }
}
