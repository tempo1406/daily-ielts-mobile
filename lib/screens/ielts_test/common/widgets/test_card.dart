import 'package:flutter/material.dart';
import 'package:ielts_learning/models/ielts_exam_model.dart';
import 'package:ielts_learning/screens/common/widgets/icon_container.dart';
import 'package:ielts_learning/screens/common/widgets/process_bar.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';

class TestCardWidget extends StatelessWidget {
  final ExamIelts ieltsExam;
  final VoidCallback? onTap;
  final IconData iconCard;
  final Color iconColor;
  final Color iconBackgroundColor;
  final LinearGradient progressColor;
  final Color buttonColor;

  const TestCardWidget({
    super.key,
    required this.ieltsExam,
    this.onTap,
    required this.iconCard,
    this.iconColor = AppColors.blueLight,
    this.iconBackgroundColor = AppColors.blueLight,
    this.progressColor = AppColors.gradientBlueLight,
    this.buttonColor = AppColors.blueLight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Test Icon
          IconContainer(
            icon: iconCard,
            backgroundColor: iconBackgroundColor.withOpacity(0.1),
            iconColor: iconColor,
            size: 24,
          ),

          SizedBox(width: 16),

          // Test Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ieltsExam.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  ieltsExam.description,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                SizedBox(height: 8),

                // Progress Bar
                ProcessBar(
                  // TODO: Update progress value
                  progress: 0.1,
                  // progress: ieltsExam.progress,
                  height: 4,
                  showValue: true,
                  progressColor: progressColor,
                  valueTextStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 16),

          // Duration and Play Button
          Column(
            children: [
              Text(
                '${ieltsExam.duration} min',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              SizedBox(height: 8),
              GestureDetector(
                onTap: onTap,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: buttonColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.play_arrow, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
