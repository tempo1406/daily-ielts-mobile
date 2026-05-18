import 'dart:convert';
import 'package:ielts_learning/models/enums/notification_type.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ielts_learning/models/notification_settings_model.dart';

@lazySingleton
class NotificationSettingsRepository {
  static const String _key = 'notification_settings';
  final SharedPreferences _prefs;

  NotificationSettingsRepository(this._prefs);

  Future<NotificationSettings> getSettings() async {
    try {
      final jsonString = _prefs.getString(_key);
      if (jsonString == null) {
        return const NotificationSettings();
      }

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return NotificationSettings.fromJson(json);
    } catch (e) {
      print('Error getting notification settings: $e');
      return const NotificationSettings();
    }
  }

  Future<bool> saveSettings(NotificationSettings settings) async {
    try {
      final jsonString = jsonEncode(settings.toJson());
      return await _prefs.setString(_key, jsonString);
    } catch (e) {
      print('Error saving notification settings: $e');
      return false;
    }
  }

  Future<bool> updateSettings({
    bool? isEnabled,
    bool? isDailyReminderEnabled,
    bool? isStreakEnabled,
    bool? isAchievementEnabled,
    bool? isNewContentEnabled,
    bool? isPracticeEnabled,
    bool? isExamEnabled,
    bool? isPromotionalEnabled,
    ReminderTimeEnum? reminderTime,
    int? customHour,
    int? customMinute,
    bool? isFCMEnabled,
    bool? isLocalNotificationEnabled,
  }) async {
    final currentSettings = await getSettings();
    final updatedSettings = currentSettings.copyWith(
      isEnabled: isEnabled ?? true,
      isDailyReminderEnabled: isDailyReminderEnabled ?? true,
      isStreakEnabled: isStreakEnabled ?? true,
      isAchievementEnabled: isAchievementEnabled ?? true,
      isNewContentEnabled: isNewContentEnabled ?? true,
      isPracticeEnabled: isPracticeEnabled ?? true,
      isExamEnabled: isExamEnabled ?? false,
      isPromotionalEnabled: isPromotionalEnabled ?? false,
      reminderTime: reminderTime ?? ReminderTimeEnum.morning,
      customHour: customHour ?? 8,
      customMinute: customMinute ?? 0,
      isFCMEnabled: isFCMEnabled ?? true,
      isLocalNotificationEnabled: isLocalNotificationEnabled ?? true,
    );

    return await saveSettings(updatedSettings);
  }

  Future<bool> resetToDefault() async {
    return await saveSettings(const NotificationSettings());
  }

  Future<bool> clearSettings() async {
    return await _prefs.remove(_key);
  }

  /// Stream để listen changes (nếu cần)
  Stream<NotificationSettings> watchSettings() async* {
    yield await getSettings();
  }
}
