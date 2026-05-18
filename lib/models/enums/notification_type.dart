import 'package:json_annotation/json_annotation.dart';

/// Enum cho các loại thông báo
enum NotificationTypeEnum {
  @JsonValue('DAILY_REMINDER')
  dailyReminder,
  @JsonValue('STREAK')
  streak,
  @JsonValue('ACHIEVEMENT')
  achievement,
  @JsonValue('NEW_CONTENT')
  newContent,
  @JsonValue('PRACTICE')
  practice,
  @JsonValue('EXAM')
  exam,
  @JsonValue('PROMOTIONAL')
  promotional,
  @JsonValue('VOCABULARY_REMINDER')
  vocabularyReminder,
}

/// Enum cho các loại thời gian nhắc nhở
enum ReminderTimeEnum {
  @JsonValue('MORNING')
  morning,
  @JsonValue('NOON')
  noon,
  @JsonValue('AFTERNOON')
  afternoon,
  @JsonValue('EVENING')
  evening,
  @JsonValue('NIGHT')
  night,
  @JsonValue('CUSTOM')
  custom,
}

extension NotificationTypeX on NotificationTypeEnum {
  String get value {
    switch (this) {
      case NotificationTypeEnum.dailyReminder:
        return 'DAILY_REMINDER';
      case NotificationTypeEnum.streak:
        return 'STREAK';
      case NotificationTypeEnum.achievement:
        return 'ACHIEVEMENT';
      case NotificationTypeEnum.newContent:
        return 'NEW_CONTENT';
      case NotificationTypeEnum.practice:
        return 'PRACTICE';
      case NotificationTypeEnum.exam:
        return 'EXAM';
      case NotificationTypeEnum.promotional:
        return 'PROMOTIONAL';
      case NotificationTypeEnum.vocabularyReminder:
        return 'VOCABULARY_REMINDER';
    }
  }
}

extension ReminderTimeX on ReminderTimeEnum {
  String get value {
    switch (this) {
      case ReminderTimeEnum.morning:
        return 'MORNING';
      case ReminderTimeEnum.noon:
        return 'NOON';
      case ReminderTimeEnum.afternoon:
        return 'AFTERNOON';
      case ReminderTimeEnum.evening:
        return 'EVENING';
      case ReminderTimeEnum.night:
        return 'NIGHT';
      case ReminderTimeEnum.custom:
        return 'CUSTOM';
    }
  }
}
