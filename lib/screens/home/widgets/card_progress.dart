import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/common/widgets/duel_value_text.dart';
import 'package:ielts_learning/screens/common/widgets/pie_chart.dart';
import 'package:ielts_learning/screens/common/widgets/process_bar.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class CardProgress extends StatefulWidget {
  final Color color;
  const CardProgress({super.key, this.color = AppColors.black});

  @override
  State<CardProgress> createState() => _CardProgressState();
}

class _CardProgressState extends State<CardProgress> {
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      color: widget.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.max,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your progress',
                      style: AppStyle.headingSmall.copyWith(
                        color: AppColors.background,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'IELTS Band',
                      style: AppStyle.bodyLarge.copyWith(
                        color: AppColors.border,
                      ),
                    ),
                  ],
                ),

                DualValueText(
                  mainValue: '6.5',
                  subValue: '/7.5',
                  mainStyle: AppStyle.displayLarge.copyWith(
                    color: AppColors.background,
                  ),
                  subStyle: AppStyle.subHeading.copyWith(
                    color: AppColors.border,
                  ),
                  spacing: 4,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Progress bar
            ProcessBar(
              progress: 6.5 / 7.5,
              height: 8,
              backgroundColor: AppColors.border,
              progressColor: AppColors.gradientPrimary,
              showValue: true,
            ),

            const SizedBox(height: 20),
            // Pie chart
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    PieChart(
                      progress: 70 / 140,
                      size: 40,
                      strokeWidth: 6,
                      progressColor: AppColors.gradientOrangeLight,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weekly goal',
                          style: AppStyle.bodyLarge.copyWith(
                            color: AppColors.border,
                          ),
                        ),
                        const SizedBox(height: 4),
                        DualValueText(
                          mainValue: '70',
                          subValue: '/140 hrs',
                          mainStyle: AppStyle.headingSmall.copyWith(
                            color: AppColors.background,
                          ),
                          subStyle: AppStyle.bodyRegular.copyWith(
                            color: AppColors.border,
                          ),
                          spacing: 4,
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    PieChart(
                      progress: 0.75,
                      size: 40,
                      strokeWidth: 6,
                      progressColor: AppColors.gradientBlueLight,
                    ),

                    const SizedBox(width: 12),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Day until',
                          style: AppStyle.bodyLarge.copyWith(
                            color: AppColors.border,
                          ),
                        ),
                        const SizedBox(height: 4),
                        DualValueText(
                          mainValue: '24',
                          subValue: '(10.12.2025)',
                          mainStyle: AppStyle.headingSmall.copyWith(
                            color: AppColors.background,
                          ),
                          subStyle: AppStyle.bodyRegular.copyWith(
                            color: AppColors.border,
                          ),
                          spacing: 4,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
