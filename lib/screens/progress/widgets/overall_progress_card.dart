import 'package:flutter/material.dart';
import 'package:ielts_learning/screens/common/widgets/duel_value_text.dart';
import 'package:ielts_learning/screens/common/widgets/process_bar.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class OverallProgressCard extends StatelessWidget {
  final double currentBand;
  final double targetBand;
  final int totalStudyHours;
  final int daysUntilExam;

  const OverallProgressCard({
    super.key,
    required this.currentBand,
    required this.targetBand,
    required this.totalStudyHours,
    required this.daysUntilExam,
  });

  @override
  Widget build(BuildContext context) {
    final progress = currentBand / targetBand;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C6EB1), Color(0xFF5343BA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decoration circles
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.trending_up_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'IELTS Progress',
                                style: AppStyle.bodyMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Current Band Score',
                          style: AppStyle.bodyRegular.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        const SizedBox(height: 4),
                        DualValueText(
                          mainValue: currentBand.toStringAsFixed(1),
                          subValue: ' / ${targetBand.toStringAsFixed(1)}',
                          mainStyle: AppStyle.displayLarge.copyWith(
                            color: Colors.white,
                            fontSize: 56,
                          ),
                          subStyle: AppStyle.headingMedium.copyWith(
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                          spacing: 4,
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Progress bar
                ProcessBar(
                  progress: progress,
                  height: 10,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  progressColor: const LinearGradient(
                    colors: [Colors.white, Color(0xFFFFD6A5)],
                  ),
                  showValue: false,
                ),

                const SizedBox(height: 24),

                // Stats Row
                Row(
                  children: [
                    Expanded(
                      child: _StatItem(
                        icon: Icons.access_time_rounded,
                        value: '$totalStudyHours hrs',
                        label: 'Total Study Time',
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    Expanded(
                      child: _StatItem(
                        icon: Icons.calendar_today_rounded,
                        value: '$daysUntilExam days',
                        label: 'Until Exam',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 18),
            const SizedBox(width: 6),
            Text(
              value,
              style: AppStyle.headingSmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppStyle.bodySmall.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
