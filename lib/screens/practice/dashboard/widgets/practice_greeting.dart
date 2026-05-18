import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class PracticeGreeting extends StatelessWidget {
  const PracticeGreeting({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Practice Mode', style: AppStyle.displayMedium),
        const SizedBox(height: 8),
        Text(
          'Choose a skill to improve your IELTS score',
          style: AppStyle.bodyLarge.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
