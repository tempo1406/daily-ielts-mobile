import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ielts_learning/models/enums/notification_type.dart';
import 'package:ielts_learning/models/vocabulary_model.dart';
import 'package:injectable/injectable.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:ielts_learning/models/notification_settings_model.dart';
import 'package:ielts_learning/utils/extensions/list_extension.dart';

/// Service xử lý Local Notifications (không cần server, không cần internet)
/// Dùng để nhắc nhở, scheduled notifications
@lazySingleton
class LocalNotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  /// Initialize local notifications
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Khởi tạo timezone
    tz.initializeTimeZones();

    // Android settings
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // iOS settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _isInitialized = true;
    print('LocalNotificationService initialized');
  }

  /// Callback khi user tap vào notification
  void _onNotificationTapped(NotificationResponse response) {
    print('Local notification tapped: ${response.payload}');
    // TODO: Navigate to appropriate screen based on payload
  }

  /// Đặt lịch thông báo hàng ngày
  Future<void> scheduleDailyReminder({
    required NotificationSettings settings,
  }) async {
    if (!_isInitialized) await initialize();

    // Check settings
    if (!settings.isEnabled ||
        !settings.isLocalNotificationEnabled ||
        !settings.isDailyReminderEnabled) {
      print('Daily reminder disabled by user settings');
      return;
    }

    try {
      final hour = settings.customHour;
      final minute = settings.customMinute;

      await _plugin.zonedSchedule(
        0, // Notification ID for daily reminder
        'Learn IELTS now!',
        'It\'s time to learn IELTS! Let\'s improve your skills!',
        _nextInstanceOfTime(hour, minute),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_reminder',
            'Daily Learning Reminder',
            channelDescription: 'Daily reminder to learn IELTS',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'daily_reminder',
      );

      print(
        'Daily reminder scheduled at $hour:${minute.toString().padLeft(2, '0')}',
      );
    } catch (e) {
      print('Error scheduling daily reminder: $e');
    }
  }

  /// Hiển thị notification ngay lập tức
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    NotificationTypeEnum? type,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      await _plugin.show(
        id,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'instant_channel',
            'Instant Notifications',
            channelDescription: 'Instant notifications',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload,
      );

      print('Instant notification shown: $title');
    } catch (e) {
      print('Error showing instant notification: $e');
    }
  }

  /// Schedule một notification cụ thể
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledTime, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'scheduled_channel',
            'Scheduled Notifications',
            channelDescription: 'Scheduled notifications',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );

      print('Notification scheduled: $title at $scheduledTime');
    } catch (e) {
      print('Error scheduling notification: $e');
    }
  }

  /// Test notifications - mỗi X giây
  Future<void> scheduleTestNotifications({
    int intervalSeconds = 5,
    int count = 10,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      final now = tz.TZDateTime.now(tz.local);

      for (int i = 0; i < count; i++) {
        final scheduledTime = now.add(
          Duration(seconds: intervalSeconds * (i + 1)),
        );

        await _plugin.zonedSchedule(
          100 + i,
          'Test Notification #${i + 1}',
          'This is test notification ${i + 1} - ${scheduledTime.hour}:${scheduledTime.minute}:${scheduledTime.second}',
          scheduledTime,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'test_channel',
              'Test Notifications',
              channelDescription: 'Test notifications',
              importance: Importance.max,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
              playSound: true,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: 'test_$i',
        );
      }

      print(
        'Scheduled $count test notifications, every $intervalSeconds seconds',
      );
    } catch (e) {
      print('Error scheduling test notifications: $e');
    }
  }

  /// Hủy notification theo ID
  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
    print('Cancelled notification id: $id');
  }

  /// Hủy tất cả notifications
  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
    print('Cancelled all notifications');
  }

  /// Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _plugin.pendingNotificationRequests();
  }

  /// Schedule vocabulary reminders với interval và time range
  Future<void> scheduleVocabularyReminders({
    required NotificationSettings settings,
    List<VocabularyModel>? vocabularyList,
  }) async {
    if (!_isInitialized) await initialize();

    final vocabSettings = settings.vocabularyReminder;

    // Check settings
    if (!settings.isEnabled ||
        !settings.isLocalNotificationEnabled ||
        !vocabSettings.isEnabled) {
      print('Vocabulary reminder disabled by user settings');
      return;
    }

    if (vocabularyList == null || vocabularyList.isEmpty) {
      print('No vocabulary to schedule reminders');
      return;
    }

    try {
      for (int i = 1000; i < 2000; i++) {
        await cancelNotification(i);
      }
      final intervalMinutes = vocabSettings.intervalMinutes;

      // Schedule reminders for the next 24 hours
      int notificationId = 1000;
      DateTime currentTime = DateTime.now();

      // Tính số lần nhắc trong 24h
      final maxNotifications = (24 * 60 ~/ intervalMinutes).clamp(0, 100);

      for (int i = 0; i < maxNotifications; i++) {
        final vocabulary = vocabularyList.random();
        currentTime = currentTime.add(Duration(minutes: intervalMinutes * i));

        // Kiểm tra có nằm trong khung giờ cho phép không
        if (!vocabSettings.isWithinActiveHours(currentTime)) {
          continue;
        }

        final scheduledTime = tz.TZDateTime.from(
          currentTime,
          tz.local,
        ).add(Duration(seconds: 10));

        print(
          'Scheduled vocabulary reminder: ${vocabulary.keyword} at $scheduledTime',
        );

        // Schedule notification với dynamic content
        await _plugin.zonedSchedule(
          notificationId++,
          'Time to learn vocabulary: ${vocabulary.keyword}',
          'It means: ${vocabulary.details.meaning ?? ''}',
          scheduledTime,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'vocabulary_reminder',
              'Vocabulary Reminder',
              channelDescription: 'Periodic vocabulary learning reminders',
              importance: Importance.high,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
              playSound: true,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: 'vocabulary_reminder',
        );

        if (notificationId >= 2000) break; // Giới hạn 1000 notifications
      }

      print(
        'Scheduled ${notificationId - 1000} vocabulary reminders, '
        'every $intervalMinutes minutes between ${vocabSettings.startHour}:00 - ${vocabSettings.endHour}:00',
      );
    } catch (e) {
      print('Error scheduling vocabulary reminders: $e');
    }
  }

  /// Cancel vocabulary reminders
  Future<void> cancelVocabularyReminders() async {
    for (int i = 1000; i < 2000; i++) {
      await cancelNotification(i);
    }
    print('Cancelled all vocabulary reminders');
  }

  /// Helper: Tính thời gian tiếp theo của giờ:phút
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }
}
