import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ielts_learning/models/enums/notification_type.dart';
import 'package:ielts_learning/models/vocabulary_reminder_settings_model.dart';
part 'notification_settings_model.freezed.dart';
part 'notification_settings_model.g.dart';

@freezed
sealed class NotificationSettings with _$NotificationSettings {
  const factory NotificationSettings({
    @Default(true) bool isEnabled,
    @Default(true) bool isDailyReminderEnabled,
    @Default(true) bool isStreakEnabled,
    @Default(true) bool isAchievementEnabled,
    @Default(true) bool isNewContentEnabled,
    @Default(true) bool isPracticeEnabled,
    @Default(false) bool isExamEnabled,
    @Default(false) bool isPromotionalEnabled,
    @Default(ReminderTimeEnum.morning) ReminderTimeEnum reminderTime,
    @Default(8) int customHour,
    @Default(0) int customMinute,
    @Default(true) bool isFCMEnabled,
    @Default(true) bool isLocalNotificationEnabled,
    @Default(VocabularyReminderSettings())
    VocabularyReminderSettings vocabularyReminder,
  }) = _NotificationSettings;

  const NotificationSettings._();

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsFromJson(json);

  /// Helper để lấy giờ nhắc nhở dựa trên ReminderTimeEnum
  int getReminderHour() {
    switch (reminderTime) {
      case ReminderTimeEnum.morning:
        return 8;
      case ReminderTimeEnum.noon:
        return 12;
      case ReminderTimeEnum.afternoon:
        return 15;
      case ReminderTimeEnum.evening:
        return 18;
      case ReminderTimeEnum.night:
        return 21;
      case ReminderTimeEnum.custom:
        return customHour;
    }
  }

  /// Check xem có nên nhận notification type này không
  bool shouldReceiveNotification(NotificationTypeEnum type) {
    if (!isEnabled) return false;

    switch (type) {
      case NotificationTypeEnum.dailyReminder:
        return isDailyReminderEnabled;
      case NotificationTypeEnum.streak:
        return isStreakEnabled;
      case NotificationTypeEnum.achievement:
        return isAchievementEnabled;
      case NotificationTypeEnum.newContent:
        return isNewContentEnabled;
      case NotificationTypeEnum.practice:
        return isPracticeEnabled;
      case NotificationTypeEnum.exam:
        return isExamEnabled;
      case NotificationTypeEnum.promotional:
        return isPromotionalEnabled;
      case NotificationTypeEnum.vocabularyReminder:
        return vocabularyReminder.isEnabled;
    }
  }
}
