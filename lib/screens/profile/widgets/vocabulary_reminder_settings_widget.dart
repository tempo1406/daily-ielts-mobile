import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/models/enums/vocabulary_type.dart';
import 'package:ielts_learning/models/vocabulary_reminder_settings_model.dart';
import 'package:ielts_learning/screens/profile/bloc/notification_setting/notification_settings_bloc.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class VocabularyReminderSettingsWidget extends StatelessWidget {
  final VocabularyReminderSettings settings;

  const VocabularyReminderSettingsWidget({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Enable toggle
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color:
                      settings.isEnabled
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : AppColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.library_books_rounded,
                  color:
                      settings.isEnabled
                          ? AppColors.primary
                          : AppColors.textSecondary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vocabulary Reminder',
                      style: AppStyle.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Periodic reminders to learn vocabulary',
                      style: AppStyle.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: settings.isEnabled,
                onChanged: (value) {
                  context.read<NotificationSettingsBloc>().add(
                    NotificationSettingsEvent.updateVocabularyReminder(
                      settings.copyWith(isEnabled: value),
                    ),
                  );
                },
                activeThumbColor: AppColors.primary,
              ),
            ],
          ),

          if (settings.isEnabled) ...[
            const SizedBox(height: 24),
            Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 24),

            // Interval setting
            _buildIntervalSetting(context),
            const SizedBox(height: 20),

            // Time range setting
            _buildTimeRangeSetting(context),
            const SizedBox(height: 20),

            // Vocabulary status filter
            _buildStatusFilter(context),
            const SizedBox(height: 20),

            // Info box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.info,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Notifications will only show during active hours and continue even when app is closed',
                      style: AppStyle.bodySmall.copyWith(
                        color: AppColors.info,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIntervalSetting(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reminder Interval',
          style: AppStyle.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildIntervalChip(context, 15),
            _buildIntervalChip(context, 30),
            _buildIntervalChip(context, 45),
            _buildIntervalChip(context, 60),
            _buildIntervalChip(context, 120),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Remind me every ${settings.intervalMinutes} minutes',
          style: AppStyle.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildIntervalChip(BuildContext context, int minutes) {
    final isSelected = settings.intervalMinutes == minutes;
    final label = minutes < 60 ? '$minutes min' : '${minutes ~/ 60} hour';

    return GestureDetector(
      onTap: () {
        context.read<NotificationSettingsBloc>().add(
          NotificationSettingsEvent.updateVocabularyReminder(
            settings.copyWith(intervalMinutes: minutes),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppStyle.bodyMedium.copyWith(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildTimeRangeSetting(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Active Hours',
          style: AppStyle.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTimePicker(
                context,
                label: 'Start',
                hour: settings.startHour,
                onTap: () => _pickStartTime(context),
              ),
            ),
            const SizedBox(width: 16),
            Icon(Icons.arrow_forward_rounded, color: AppColors.textSecondary),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTimePicker(
                context,
                label: 'End',
                hour: settings.endHour,
                onTap: () => _pickEndTime(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Reminders active from ${_formatHour(settings.startHour)} to ${_formatHour(settings.endHour)}',
          style: AppStyle.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildTimePicker(
    BuildContext context, {
    required String label,
    required int hour,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: AppStyle.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatHour(hour),
              style: AppStyle.bodyLarge.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Vocabulary Status',
          style: AppStyle.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildStatusChip(
              context,
              VocabularyStatusEnum.learning,
              'Learning',
              Icons.school_rounded,
            ),
            _buildStatusChip(
              context,
              VocabularyStatusEnum.learned,
              'Learned',
              Icons.check_circle_rounded,
            ),
            _buildStatusChip(
              context,
              VocabularyStatusEnum.all,
              'All',
              Icons.apps_rounded,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _getStatusDescription(),
          style: AppStyle.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildStatusChip(
    BuildContext context,
    VocabularyStatusEnum status,
    String label,
    IconData icon,
  ) {
    final isSelected = settings.selectedStatus == status;

    return GestureDetector(
      onTap: () {
        context.read<NotificationSettingsBloc>().add(
          NotificationSettingsEvent.updateVocabularyReminder(
            settings.copyWith(selectedStatus: status),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppStyle.bodyMedium.copyWith(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatHour(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00';
  }

  String _getStatusDescription() {
    if (settings.selectedStatus == VocabularyStatusEnum.all) {
      return 'Showing reminders for all vocabulary';
    } else {
      return 'Showing reminders for ${settings.selectedStatus.value} vocabulary';
    }
  }

  Future<void> _pickStartTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: settings.startHour, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (time != null && context.mounted) {
      context.read<NotificationSettingsBloc>().add(
        NotificationSettingsEvent.updateVocabularyReminder(
          settings.copyWith(startHour: time.hour),
        ),
      );
    }
  }

  Future<void> _pickEndTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: settings.endHour, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (time != null && context.mounted) {
      context.read<NotificationSettingsBloc>().add(
        NotificationSettingsEvent.updateVocabularyReminder(
          settings.copyWith(endHour: time.hour),
        ),
      );
    }
  }
}
