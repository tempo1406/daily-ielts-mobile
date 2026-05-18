part of 'notification_settings_bloc.dart';

@freezed
sealed class NotificationSettingsEvent with _$NotificationSettingsEvent {
  const factory NotificationSettingsEvent.loadSettings() = _LoadSettings;
  const factory NotificationSettingsEvent.updateSettings(
    NotificationSettings settings,
  ) = _UpdateSettings;
  const factory NotificationSettingsEvent.updateSettingsOptimistic(
    NotificationSettings settings,
  ) = _UpdateSettingsOptimistic;
  const factory NotificationSettingsEvent.toggleNotifications(bool enabled) =
      _ToggleNotifications;
  const factory NotificationSettingsEvent.toggleDailyReminder(bool enabled) =
      _ToggleDailyReminder;
  const factory NotificationSettingsEvent.toggleStreak(bool enabled) =
      _ToggleStreak;
  const factory NotificationSettingsEvent.toggleAchievement(bool enabled) =
      _ToggleAchievement;
  const factory NotificationSettingsEvent.toggleNewContent(bool enabled) =
      _ToggleNewContent;
  const factory NotificationSettingsEvent.togglePractice(bool enabled) =
      _TogglePractice;
  const factory NotificationSettingsEvent.toggleExam(bool enabled) =
      _ToggleExam;
  const factory NotificationSettingsEvent.togglePromotional(bool enabled) =
      _TogglePromotional;
  const factory NotificationSettingsEvent.updateReminderTime(
    ReminderTimeEnum time,
    int? customHour,
    int? customMinute,
  ) = _UpdateReminderTime;
  const factory NotificationSettingsEvent.updateVocabularyReminder(
    VocabularyReminderSettings vocabularyReminder,
  ) = _UpdateVocabularyReminder;
  const factory NotificationSettingsEvent.resetToDefault() = _ResetToDefault;
  const factory NotificationSettingsEvent.testNotifications({
    @Default(5) int intervalSeconds,
    @Default(10) int count,
  }) = _TestNotifications;
}
