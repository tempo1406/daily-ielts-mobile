import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/models/enums/notification_type.dart';
import 'package:ielts_learning/screens/profile/bloc/notification_setting/notification_settings_bloc.dart';
import 'package:ielts_learning/screens/profile/widgets/vocabulary_reminder_settings_widget.dart';
import 'package:ielts_learning/utils/themes/app_colors.dart';
import 'package:ielts_learning/utils/themes/app_style.dart';

class NotificationSettingsBottomSheet extends StatelessWidget {
  const NotificationSettingsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              getIt<NotificationSettingsBloc>()
                ..add(const NotificationSettingsEvent.loadSettings()),
      child: const _NotificationSettingsView(),
    );
  }
}

class _NotificationSettingsView extends StatelessWidget {
  const _NotificationSettingsView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationSettingsBloc, NotificationSettingsState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state.isLoading && state.settings == null) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.8,
            padding: const EdgeInsets.only(bottom: 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final settings = state.settings;
        if (settings == null) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.8,
            padding: const EdgeInsets.only(bottom: 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: const Center(child: Text('Failed to load settings')),
          );
        }

        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          padding: const EdgeInsets.only(bottom: 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundSecondary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Notification Settings',
                        style: AppStyle.subHeadingMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // Reset button
                    GestureDetector(
                      onTap: () {
                        _showResetDialog(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Reset',
                          style: AppStyle.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Master toggle
                      _buildMasterToggle(context, settings),
                      const SizedBox(height: 24),

                      // Notification types
                      if (settings.isEnabled) ...[
                        _buildSectionHeader('Notification Types'),
                        const SizedBox(height: 16),
                        _buildNotificationTypeCard(context, settings),
                        const SizedBox(height: 24),

                        // Daily reminder settings
                        _buildSectionHeader('Daily Reminder'),
                        const SizedBox(height: 16),
                        _buildDailyReminderCard(context, settings),
                        const SizedBox(height: 24),

                        // Vocabulary Reminder Settings
                        _buildSectionHeader('Vocabulary Reminder'),
                        const SizedBox(height: 16),
                        VocabularyReminderSettingsWidget(
                          settings: settings.vocabularyReminder,
                        ),
                        const SizedBox(height: 24),

                        // Test Notifications
                        _buildSectionHeader('Test Notifications'),
                        const SizedBox(height: 16),
                        _buildTestNotificationCard(context),
                        const SizedBox(height: 24),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMasterToggle(BuildContext context, settings) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:
            settings.isEnabled
                ? AppColors.primary.withValues(alpha: 0.1)
                : AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              settings.isEnabled
                  ? AppColors.primary.withValues(alpha: 0.3)
                  : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: settings.isEnabled ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              settings.isEnabled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All Notifications',
                  style: AppStyle.bodyLarge.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  settings.isEnabled
                      ? 'Notifications are enabled'
                      : 'Notifications are disabled',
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
                NotificationSettingsEvent.toggleNotifications(value),
              );
            },
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppStyle.bodyLarge.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildNotificationTypeCard(BuildContext context, settings) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildToggleItem(
            context,
            icon: Icons.event_repeat_rounded,
            title: 'Daily Reminder',
            subtitle: 'Remind you to learn every day',
            value: settings.isDailyReminderEnabled,
            onChanged: (value) {
              context.read<NotificationSettingsBloc>().add(
                NotificationSettingsEvent.toggleDailyReminder(value),
              );
            },
          ),
          _buildDivider(),
          _buildToggleItem(
            context,
            icon: Icons.local_fire_department_rounded,
            title: 'Streak',
            subtitle: 'Notify about your learning streak',
            value: settings.isStreakEnabled,
            onChanged: (value) {
              context.read<NotificationSettingsBloc>().add(
                NotificationSettingsEvent.toggleStreak(value),
              );
            },
          ),
          _buildDivider(),
          _buildToggleItem(
            context,
            icon: Icons.emoji_events_rounded,
            title: 'Achievement',
            subtitle: 'Get notified about achievements',
            value: settings.isAchievementEnabled,
            onChanged: (value) {
              context.read<NotificationSettingsBloc>().add(
                NotificationSettingsEvent.toggleAchievement(value),
              );
            },
          ),
          _buildDivider(),
          _buildToggleItem(
            context,
            icon: Icons.auto_stories_rounded,
            title: 'New Content',
            subtitle: 'Notify about new lessons & tests',
            value: settings.isNewContentEnabled,
            onChanged: (value) {
              context.read<NotificationSettingsBloc>().add(
                NotificationSettingsEvent.toggleNewContent(value),
              );
            },
          ),
          _buildDivider(),
          _buildToggleItem(
            context,
            icon: Icons.edit_note_rounded,
            title: 'Practice',
            subtitle: 'Remind you to practice',
            value: settings.isPracticeEnabled,
            onChanged: (value) {
              context.read<NotificationSettingsBloc>().add(
                NotificationSettingsEvent.togglePractice(value),
              );
            },
          ),
          _buildDivider(),
          _buildToggleItem(
            context,
            icon: Icons.assignment_rounded,
            title: 'Exam',
            subtitle: 'Notify about exam schedules',
            value: settings.isExamEnabled,
            onChanged: (value) {
              context.read<NotificationSettingsBloc>().add(
                NotificationSettingsEvent.toggleExam(value),
              );
            },
          ),
          _buildDivider(),
          _buildToggleItem(
            context,
            icon: Icons.campaign_rounded,
            title: 'Promotional',
            subtitle: 'Updates about offers & news',
            value: settings.isPromotionalEnabled,
            onChanged: (value) {
              context.read<NotificationSettingsBloc>().add(
                NotificationSettingsEvent.togglePromotional(value),
              );
            },
          ),
          _buildDivider(),
          _buildToggleItem(
            context,
            icon: Icons.library_books_rounded,
            title: 'Vocabulary Reminder',
            subtitle: 'Periodic vocabulary learning reminders',
            value: settings.vocabularyReminder.isEnabled,
            onChanged: (value) {
              context.read<NotificationSettingsBloc>().add(
                NotificationSettingsEvent.updateVocabularyReminder(
                  settings.vocabularyReminder.copyWith(isEnabled: value),
                ),
              );
            },
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDailyReminderCard(BuildContext context, settings) {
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
          Text(
            'Reminder Time',
            style: AppStyle.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTimeChip(
                context,
                label: '🌅 Morning (8:00)',
                time: ReminderTimeEnum.morning,
                isSelected: settings.reminderTime == ReminderTimeEnum.morning,
              ),
              _buildTimeChip(
                context,
                label: '☀️ Noon (12:00)',
                time: ReminderTimeEnum.noon,
                isSelected: settings.reminderTime == ReminderTimeEnum.noon,
              ),
              _buildTimeChip(
                context,
                label: '🌤️ Afternoon (15:00)',
                time: ReminderTimeEnum.afternoon,
                isSelected: settings.reminderTime == ReminderTimeEnum.afternoon,
              ),
              _buildTimeChip(
                context,
                label: '🌆 Evening (18:00)',
                time: ReminderTimeEnum.evening,
                isSelected: settings.reminderTime == ReminderTimeEnum.evening,
              ),
              _buildTimeChip(
                context,
                label: '🌙 Night (21:00)',
                time: ReminderTimeEnum.night,
                isSelected: settings.reminderTime == ReminderTimeEnum.night,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (settings.reminderTime == ReminderTimeEnum.custom)
            _buildCustomTimePicker(context, settings),
        ],
      ),
    );
  }

  Widget _buildTimeChip(
    BuildContext context, {
    required String label,
    required ReminderTimeEnum time,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        context.read<NotificationSettingsBloc>().add(
          NotificationSettingsEvent.updateReminderTime(time, null, null),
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

  Widget _buildCustomTimePicker(BuildContext context, settings) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.access_time_rounded, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(
            'Custom Time:',
            style: AppStyle.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _pickTime(context, settings),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${settings.customHour.toString().padLeft(2, '0')}:${settings.customMinute.toString().padLeft(2, '0')}',
                style: AppStyle.bodyLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: isLast ? 16 : 0,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color:
                  value
                      ? AppColors.primary.withValues(alpha: 0.1)
                      : AppColors.backgroundSecondary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: value ? AppColors.primary : AppColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppStyle.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppStyle.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(height: 1, color: AppColors.border),
    );
  }

  Future<void> _pickTime(BuildContext context, settings) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.customHour,
        minute: settings.customMinute,
      ),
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
        NotificationSettingsEvent.updateReminderTime(
          ReminderTimeEnum.custom,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  Widget _buildTestNotificationCard(BuildContext context) {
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.bug_report_rounded,
                  color: AppColors.warning,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Test Notifications',
                      style: AppStyle.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Send 10 test notifications every 5 seconds',
                      style: AppStyle.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                context.read<NotificationSettingsBloc>().add(
                  const NotificationSettingsEvent.testNotifications(),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start Test'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warning,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.info,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Keep app in background to see notifications',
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
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              'Reset Settings',
              style: AppStyle.subHeadingMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              'Are you sure you want to reset all notification settings to default?',
              style: AppStyle.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  'Cancel',
                  style: AppStyle.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  context.read<NotificationSettingsBloc>().add(
                    const NotificationSettingsEvent.resetToDefault(),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Reset',
                  style: AppStyle.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
    );
  }
}
