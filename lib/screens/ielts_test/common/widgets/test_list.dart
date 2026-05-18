import 'package:flutter/material.dart';
import 'package:ielts_learning/models/ielts_exam_model.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/empty_list.dart';
import 'package:ielts_learning/screens/ielts_test/common/widgets/test_card.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class TestsListWidget extends StatelessWidget {
  final IconData iconCard;
  final List<ExamIelts> ieltsExam;
  final Function(ExamIelts)? onTestTap;
  final Color iconColor;
  final Color iconBackgroundColor;
  final LinearGradient progressColor;
  final Color buttonColor;

  const TestsListWidget({
    super.key,
    required this.ieltsExam,
    required this.iconCard,
    this.onTestTap,
    this.iconColor = AppColors.blueLight,
    this.iconBackgroundColor = AppColors.blueLight,
    this.progressColor = AppColors.gradientBlueLight,
    this.buttonColor = AppColors.blueLight,
  });

  @override
  Widget build(BuildContext context) {
    if (ieltsExam.isEmpty) {
      return EmptyListWidget();
    }

    return Column(
      children:
          ieltsExam.map((test) {
            return TestCardWidget(
              ieltsExam: test,
              iconCard: iconCard,
              iconColor: iconColor,
              iconBackgroundColor: iconBackgroundColor,
              progressColor: progressColor,
              buttonColor: buttonColor,
              onTap: onTestTap != null ? () => onTestTap!(test) : null,
            );
          }).toList(),
    );
  }
}
