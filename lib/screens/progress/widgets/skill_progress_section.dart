import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/screens/common/widgets/process_bar.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class SkillProgressSection extends StatelessWidget {
  const SkillProgressSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudyTimeBloc, StudyTimeState>(
      builder: (context, state) {
        final studyTime = state.studyTime;

        return Column(
          children: [
            _SkillProgressCard(
              skillName: 'Listening',
              icon: Icons.headphones_rounded,
              currentScore: 7.0,
              targetScore: 8.0,
              progress: 0.75,
              studyHours: studyTime?.getHoursForSkill(SkillType.listening) ?? 0,
              gradient: const LinearGradient(
                colors: [Color(0xFF4CB8FF), Color(0xFF2A6FD6)],
              ),
              backgroundColor: const Color(0xFFE3F2FD),
            ),
            const SizedBox(height: 12),
            _SkillProgressCard(
              skillName: 'Reading',
              icon: Icons.menu_book_rounded,
              currentScore: 6.5,
              targetScore: 7.5,
              progress: 0.65,
              studyHours: studyTime?.getHoursForSkill(SkillType.reading) ?? 0,
              gradient: const LinearGradient(
                colors: [Color(0xFFE53E3E), Color(0xFFFF6B6B)],
              ),
              backgroundColor: const Color(0xFFFFEBEE),
            ),
            const SizedBox(height: 12),
            _SkillProgressCard(
              skillName: 'Writing',
              icon: Icons.edit_note_rounded,
              currentScore: 6.0,
              targetScore: 7.0,
              progress: 0.60,
              studyHours: studyTime?.getHoursForSkill(SkillType.writing) ?? 0,
              gradient: AppColors.gradientOrangeLight,
              backgroundColor: const Color(0xFFFFF4E6),
            ),
            const SizedBox(height: 12),
            _SkillProgressCard(
              skillName: 'Speaking',
              icon: Icons.mic_rounded,
              currentScore: 7.5,
              targetScore: 8.0,
              progress: 0.85,
              studyHours: studyTime?.getHoursForSkill(SkillType.speaking) ?? 0,
              gradient: AppColors.gradientPrimary,
              backgroundColor: const Color(0xFFF3E5F5),
            ),
          ],
        );
      },
    );
  }
}

class _SkillProgressCard extends StatelessWidget {
  final String skillName;
  final IconData icon;
  final double currentScore;
  final double targetScore;
  final double progress;
  final double studyHours;
  final LinearGradient gradient;
  final Color backgroundColor;

  const _SkillProgressCard({
    required this.skillName,
    required this.icon,
    required this.currentScore,
    required this.targetScore,
    required this.progress,
    required this.studyHours,
    required this.gradient,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ShaderMask(
                  shaderCallback: (bounds) => gradient.createShader(bounds),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
              ),

              const SizedBox(width: 16),

              // Skill info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      skillName,
                      style: AppStyle.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Band ${currentScore.toStringAsFixed(1)} / ${targetScore.toStringAsFixed(1)}',
                      style: AppStyle.bodyRegular.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Score badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  currentScore.toStringAsFixed(1),
                  style: AppStyle.bodyLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Progress bar
          ProcessBar(
            progress: progress,
            height: 8,
            backgroundColor: AppColors.border.withValues(alpha: 0.3),
            progressColor: gradient,
            showValue: true,
            valueTextStyle: AppStyle.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 12),

          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                label: 'Tests',
                value: '24',
                icon: Icons.assignment_outlined,
              ),
              Container(
                width: 1,
                height: 30,
                color: AppColors.border.withValues(alpha: 0.3),
              ),
              _StatItem(
                label: 'Avg Score',
                value: currentScore.toStringAsFixed(1),
                icon: Icons.star_outline_rounded,
              ),
              Container(
                width: 1,
                height: 30,
                color: AppColors.border.withValues(alpha: 0.3),
              ),
              _StatItem(
                label: 'Time',
                value: '${studyHours.toStringAsFixed(1)}h',
                icon: Icons.access_time_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppStyle.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppStyle.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
