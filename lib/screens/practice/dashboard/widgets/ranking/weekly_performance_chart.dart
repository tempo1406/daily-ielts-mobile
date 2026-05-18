import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/common/widgets/bar_chart.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class WeeklyPerformanceChart extends StatelessWidget {
  const WeeklyPerformanceChart({super.key});

  @override
  Widget build(BuildContext context) {
    final chartData = [
      BarChartData(label: 'Mon', value: 85.0, color: AppColors.primary),
      BarChartData(label: 'Tue', value: 92.0, color: AppColors.primary),
      BarChartData(label: 'Wed', value: 78.0, color: AppColors.primary),
      BarChartData(
        label: 'Thu',
        value: 95.0,
        color: AppColors.primary,
        isHighlighted: true,
      ),
      BarChartData(label: 'Fri', value: 88.0, color: AppColors.primary),
      BarChartData(label: 'Sat', value: 90.0, color: AppColors.primary),
      BarChartData(label: 'Sun', value: 87.0, color: AppColors.primary),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.bar_chart_rounded,
                  color: AppColors.blue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This Week\'s Activity',
                      style: AppStyle.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Your daily practice scores',
                      style: AppStyle.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            height: 190,
            constraints: const BoxConstraints(minHeight: 170, maxHeight: 190),
            child: BarChart(
              data: chartData,
              maxHeight: 110,
              showLabels: true,
              showValues: true,
              animate: true,
            ),
          ),
        ],
      ),
    );
  }
}

