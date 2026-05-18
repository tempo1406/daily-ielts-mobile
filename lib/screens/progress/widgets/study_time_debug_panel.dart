import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/models/study_time_model.dart';
import 'package:ielts_learning/screens/progress/bloc/study_time_bloc.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

/// Debug panel để test study time tracking
/// Chỉ dùng cho development, xóa khi production
class StudyTimeDebugPanel extends StatelessWidget {
  const StudyTimeDebugPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bug_report, color: Colors.amber),
              const SizedBox(width: 8),
              Text(
                'Study Time Debug Panel',
                style: AppStyle.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.amber.shade900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Add time buttons
          Text(
            'Add Study Time:',
            style: AppStyle.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _AddTimeButton(
                label: 'Listening +30m',
                skill: SkillType.listening,
                minutes: 30,
                color: const Color(0xFF4CB8FF),
              ),
              _AddTimeButton(
                label: 'Reading +30m',
                skill: SkillType.reading,
                minutes: 30,
                color: const Color(0xFFE53E3E),
              ),
              _AddTimeButton(
                label: 'Writing +30m',
                skill: SkillType.writing,
                minutes: 30,
                color: AppColors.orange,
              ),
              _AddTimeButton(
                label: 'Speaking +30m',
                skill: SkillType.speaking,
                minutes: 30,
                color: AppColors.primary,
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // Current data display
          BlocBuilder<StudyTimeBloc, StudyTimeState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final studyTime = state.studyTime;
              final weeklyTime = state.weeklyStudyTime;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current Data:',
                    style: AppStyle.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (studyTime != null) ...[
                    _DataRow(
                      label: 'Total',
                      value: '${studyTime.totalHours.toStringAsFixed(1)}h',
                    ),
                    _DataRow(
                      label: 'Listening',
                      value:
                          '${studyTime.getHoursForSkill(SkillType.listening).toStringAsFixed(1)}h',
                    ),
                    _DataRow(
                      label: 'Reading',
                      value:
                          '${studyTime.getHoursForSkill(SkillType.reading).toStringAsFixed(1)}h',
                    ),
                    _DataRow(
                      label: 'Writing',
                      value:
                          '${studyTime.getHoursForSkill(SkillType.writing).toStringAsFixed(1)}h',
                    ),
                    _DataRow(
                      label: 'Speaking',
                      value:
                          '${studyTime.getHoursForSkill(SkillType.speaking).toStringAsFixed(1)}h',
                    ),
                  ] else
                    const Text('No data yet'),

                  if (weeklyTime != null) ...[
                    const SizedBox(height: 12),
                    _DataRow(
                      label: 'This Week',
                      value: '${weeklyTime.totalWeeklyMinutes} min',
                    ),
                    Text(
                      'Daily: ${weeklyTime.weeklyMinutes.join(", ")}',
                      style: AppStyle.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),

          const SizedBox(height: 16),

          // Clear button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                context.read<StudyTimeBloc>().add(
                  const StudyTimeEvent.clearStudyTime(),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Study time data cleared')),
                );
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Clear All Data'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTimeButton extends StatelessWidget {
  final String label;
  final SkillType skill;
  final int minutes;
  final Color color;

  const _AddTimeButton({
    required this.label,
    required this.skill,
    required this.minutes,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        context.read<StudyTimeBloc>().add(
          StudyTimeEvent.addStudyTime(skill: skill, minutes: minutes),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added $minutes minutes to ${skill.name}'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      child: Text(label),
    );
  }
}

class _DataRow extends StatelessWidget {
  final String label;
  final String value;

  const _DataRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: AppStyle.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
