import 'package:flutter/material.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class ProgressBarWidget extends StatelessWidget {
  final double progressPercentage;
  final String progressText;

  const ProgressBarWidget({
    super.key,
    required this.progressPercentage,
    required this.progressText,
  });

  Color get _progressColor {
    if (progressPercentage >= 1.0) {
      return AppColors.green; // Hoàn thành 100%
    } else if (progressPercentage >= 0.7) {
      return AppColors.blue; // Gần hoàn thành (70-99%)
    } else if (progressPercentage >= 0.3) {
      return AppColors.orange; // Đang tiến hành (30-69%)
    } else {
      return AppColors.red; // Mới bắt đầu (0-29%)
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress bar with border
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: _progressColor.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2.5),
            child: Stack(
              children: [
                // Background (empty part)
                Container(color: _progressColor.withOpacity(0.1)),
                // Progress filled part
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progressPercentage.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _progressColor,
                          _progressColor.withOpacity(0.8),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Progress text
        Text(
          progressText,
          style: AppStyle.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
