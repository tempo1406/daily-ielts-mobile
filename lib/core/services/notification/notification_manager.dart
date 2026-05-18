import 'package:ielts_learning/core/di/injection.dart';
import 'package:ielts_learning/data/repositories/vocabulary_repository.dart';
import 'package:ielts_learning/models/enums/notification_type.dart';
import 'package:injectable/injectable.dart';
import 'package:ielts_learning/core/services/notification/local_notification_service.dart';
import 'package:ielts_learning/core/services/notification/firebase_notification_service.dart';
import 'package:ielts_learning/data/repositories/notification_settings_repository.dart';
import 'package:ielts_learning/models/notification_settings_model.dart';
import 'package:ielts_learning/models/vocabulary_reminder_settings_model.dart';

@lazySingleton
class NotificationManager {
  final LocalNotificationService _localService;
  final FirebaseNotificationService _fcmService;
  final NotificationSettingsRepository _settingsRepo;

  NotificationManager(this._localService, this._fcmService, this._settingsRepo);

  /// Initialize all notification services
  Future<void> initialize() async {
    print('Initializing NotificationManager...');

    // Get user settings
    final settings = await _settingsRepo.getSettings();

    // Initialize local notifications (luôn init vì cần cho cả FCM)
    await _localService.initialize();

    // Initialize FCM nếu user enable
    if (settings.isFCMEnabled && settings.isEnabled) {
      await _fcmService.initialize();

      // Subscribe to topics based on settings
      await _fcmService.updateTopicSubscriptions(settings);
    }

    // Schedule daily reminder nếu user enable
    if (settings.isLocalNotificationEnabled && settings.isEnabled) {
      await scheduleDailyReminder();
    }

    // Schedule vocabulary reminders nếu user enable
    if (settings.vocabularyReminder.isEnabled && settings.isEnabled) {
      await scheduleVocabularyReminders();
    }

    print('NotificationManager initialized successfully');
  }

  /// Schedule daily reminder dựa trên user settings
  Future<void> scheduleDailyReminder() async {
    final settings = await _settingsRepo.getSettings();
    await _localService.scheduleDailyReminder(settings: settings);
  }

  /// Schedule vocabulary reminders dựa trên user settings
  // TODO: Implement this if have more than one list vocabulary
  Future<void> scheduleVocabularyReminders() async {
    final settings = await _settingsRepo.getSettings();
    final vocabularyStatus = settings.vocabularyReminder.selectedStatus;
    final vocabularyList = await getIt<VocabularyRepository>().getVocabularies(
      status: vocabularyStatus,
    );

    await _localService.scheduleVocabularyReminders(
      settings: settings,
      vocabularyList: vocabularyList.dataOrNull?.data,
    );
  }

  /// Cancel vocabulary reminders
  Future<void> cancelVocabularyReminders() async {
    await _localService.cancelVocabularyReminders();
  }

  /// Update settings và apply changes
  Future<void> updateSettings(NotificationSettings newSettings) async {
    // Save settings
    await _settingsRepo.saveSettings(newSettings);

    // Apply changes
    await _applySettings(newSettings);
  }

  /// Apply settings changes to services
  Future<void> _applySettings(NotificationSettings settings) async {
    // Cancel tất cả nếu user tắt notifications
    if (!settings.isEnabled) {
      await _localService.cancelAllNotifications();
      await _fcmService.deleteToken();
      return;
    }

    // Update FCM subscriptions
    if (settings.isFCMEnabled) {
      await _fcmService.updateTopicSubscriptions(settings);
    } else {
      // Unsubscribe và delete token
      await _fcmService.updateTopicSubscriptions(
        settings.copyWith(isFCMEnabled: false),
      );
    }

    // Reschedule daily reminder với thời gian mới
    if (settings.isLocalNotificationEnabled &&
        settings.isDailyReminderEnabled) {
      await _localService.cancelNotification(0); // Cancel old reminder
      await scheduleDailyReminder(); // Schedule new one
    } else {
      await _localService.cancelNotification(0); // Cancel if disabled
    }

    // Reschedule vocabulary reminders
    if (settings.isLocalNotificationEnabled &&
        settings.vocabularyReminder.isEnabled) {
      await cancelVocabularyReminders(); // Cancel old reminders
      await scheduleVocabularyReminders(); // Schedule new ones
    } else {
      await cancelVocabularyReminders(); // Cancel if disabled
    }
  }

  /// Show instant notification
  Future<void> showInstantNotification({
    required String title,
    required String body,
    NotificationTypeEnum? type,
    Map<String, dynamic>? data,
  }) async {
    final settings = await _settingsRepo.getSettings();

    // Check if user allows this type of notification
    if (type != null && !settings.shouldReceiveNotification(type)) {
      print('Notification type $type is disabled by user');
      return;
    }

    await _localService.showInstantNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      payload: data?.toString(),
      type: type,
    );
  }

  /// Schedule a specific notification
  Future<void> scheduleNotification({
    required String title,
    required String body,
    required DateTime scheduledTime,
    NotificationTypeEnum? type,
    Map<String, dynamic>? data,
  }) async {
    final settings = await _settingsRepo.getSettings();

    if (type != null && !settings.shouldReceiveNotification(type)) {
      print('Notification type $type is disabled by user');
      return;
    }

    await _localService.scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      scheduledTime: scheduledTime,
      payload: data?.toString(),
    );
  }

  /// Test notifications (for development)
  Future<void> scheduleTestNotifications({
    int intervalSeconds = 5,
    int count = 10,
  }) async {
    await _localService.scheduleTestNotifications(
      intervalSeconds: intervalSeconds,
      count: count,
    );
  }

  /// Get current FCM token
  String? get fcmToken => _fcmService.fcmToken;

  /// Get current settings
  Future<NotificationSettings> getSettings() async {
    return await _settingsRepo.getSettings();
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _localService.cancelAllNotifications();
  }

  /// Reset settings to default
  Future<void> resetSettings() async {
    await _settingsRepo.resetToDefault();
    final defaultSettings = await _settingsRepo.getSettings();
    await _applySettings(defaultSettings);
  }

  // ============= Convenience methods cho từng loại notification =============

  /// Show streak notification
  Future<void> showStreakNotification({
    required int currentStreak,
    required int longestStreak,
  }) async {
    await showInstantNotification(
      title: 'Streak $currentStreak days!',
      body:
          'You have been learning continuously for $currentStreak days! Record: $longestStreak days',
      type: NotificationTypeEnum.streak,
      data: {
        'type': 'streak',
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
      },
    );
  }

  /// Show achievement notification
  Future<void> showAchievementNotification({
    required String achievementName,
    required String description,
  }) async {
    await showInstantNotification(
      title: 'New achievement: $achievementName',
      body: description,
      type: NotificationTypeEnum.achievement,
      data: {'type': 'achievement', 'name': achievementName},
    );
  }

  /// Show practice reminder
  Future<void> showPracticeReminder({required String skillType}) async {
    await showInstantNotification(
      title: 'Practice $skillType',
      body:
          'It has been a long time since you last practiced $skillType. Try it now!',
      type: NotificationTypeEnum.practice,
      data: {'type': 'practice', 'skill': skillType},
    );
  }

  /// Show new content notification
  Future<void> showNewContentNotification({
    required String contentType,
    required String title,
  }) async {
    await showInstantNotification(
      title: 'New content: $title',
      body: 'There is new $contentType for you!',
      type: NotificationTypeEnum.newContent,
      data: {'type': 'new_content', 'contentType': contentType, 'title': title},
    );
  }

  /// Show exam reminder
  Future<void> showExamReminder({
    required String examName,
    required DateTime examTime,
  }) async {
    await showInstantNotification(
      title: 'Exam reminder: $examName',
      body:
          'The exam will take place on ${examTime.day}/${examTime.month}/${examTime.year}',
      type: NotificationTypeEnum.exam,
      data: {
        'type': 'exam',
        'examName': examName,
        'examTime': examTime.toIso8601String(),
      },
    );
  }

  // ============= Settings shortcuts =============

  /// Enable/disable tất cả notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    final settings = await getSettings();
    await updateSettings(settings.copyWith(isEnabled: enabled));
  }

  /// Enable/disable FCM
  Future<void> setFCMEnabled(bool enabled) async {
    final settings = await getSettings();
    await updateSettings(settings.copyWith(isFCMEnabled: enabled));
  }

  /// Enable/disable local notifications
  Future<void> setLocalNotificationsEnabled(bool enabled) async {
    final settings = await getSettings();
    await updateSettings(
      settings.copyWith(isLocalNotificationEnabled: enabled),
    );
  }

  /// Update reminder time
  Future<void> setReminderTime(
    ReminderTimeEnum time, {
    int? customHour,
    int? customMinute,
  }) async {
    final settings = await getSettings();
    await updateSettings(
      settings.copyWith(
        reminderTime: time,
        customHour: customHour ?? 0,
        customMinute: customMinute ?? 0,
      ),
    );
  }

  /// Enable/disable specific notification type
  Future<void> setNotificationTypeEnabled(
    NotificationTypeEnum type,
    bool enabled,
  ) async {
    final settings = await getSettings();

    switch (type) {
      case NotificationTypeEnum.dailyReminder:
        await updateSettings(
          settings.copyWith(isDailyReminderEnabled: enabled),
        );
        break;
      case NotificationTypeEnum.streak:
        await updateSettings(settings.copyWith(isStreakEnabled: enabled));
        break;
      case NotificationTypeEnum.achievement:
        await updateSettings(settings.copyWith(isAchievementEnabled: enabled));
        break;
      case NotificationTypeEnum.newContent:
        await updateSettings(settings.copyWith(isNewContentEnabled: enabled));
        break;
      case NotificationTypeEnum.practice:
        await updateSettings(settings.copyWith(isPracticeEnabled: enabled));
        break;
      case NotificationTypeEnum.exam:
        await updateSettings(settings.copyWith(isExamEnabled: enabled));
        break;
      case NotificationTypeEnum.promotional:
        await updateSettings(settings.copyWith(isPromotionalEnabled: enabled));
        break;
      case NotificationTypeEnum.vocabularyReminder:
        await updateSettings(
          settings.copyWith(
            vocabularyReminder: settings.vocabularyReminder.copyWith(
              isEnabled: enabled,
            ),
          ),
        );
        break;
    }
  }

  /// Update vocabulary reminder settings
  Future<void> updateVocabularyReminderSettings(
    VocabularyReminderSettings vocabSettings,
  ) async {
    final settings = await getSettings();
    await updateSettings(settings.copyWith(vocabularyReminder: vocabSettings));
  }
}
