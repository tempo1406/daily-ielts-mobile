import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:ielts_learning/models/notification_settings_model.dart'
    as app_settings;

@lazySingleton
class FirebaseNotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localPlugin =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  bool _isInitialized = false;

  String? get fcmToken => _fcmToken;

  /// Initialize Firebase Cloud Messaging
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Request permission
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      print('FCM Permission status: ${settings.authorizationStatus}');

      // Initialize local plugin for showing FCM notifications
      await _initializeLocalPlugin();

      // Setup listeners
      _setupMessageHandlers();
      _setupTokenRefreshListener();

      // Get FCM token
      await _getFCMToken();

      _isInitialized = true;
      print('FirebaseNotificationService initialized');
    } catch (e) {
      print('Error initializing FCM: $e');
    }
  }

  /// Initialize local notification plugin (để hiện FCM messages)
  Future<void> _initializeLocalPlugin() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  /// Callback khi user tap notification
  void _onNotificationTapped(NotificationResponse response) {
    print('FCM notification tapped: ${response.payload}');
    // TODO: Navigate based on payload/data
  }

  /// Setup message handlers
  void _setupMessageHandlers() {
    // Foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Background/terminated - khi user tap notification để mở app
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

    // Check initial message (nếu app mở từ terminated state)
    _checkInitialMessage();
  }

  /// Handle message khi app đang mở (foreground)
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print('Received foreground message: ${message.messageId}');

    final notification = message.notification;
    if (notification != null) {
      // Hiện notification locally
      await _showLocalNotification(
        title: notification.title ?? 'Notification',
        body: notification.body ?? '',
        data: message.data,
      );
    }
  }

  /// Handle message khi app ở background và user tap vào
  void _handleBackgroundMessage(RemoteMessage message) {
    print('User opened app from notification: ${message.messageId}');
    // TODO: Navigate to appropriate screen
  }

  /// Check initial message khi app mở từ terminated state
  Future<void> _checkInitialMessage() async {
    final message = await _messaging.getInitialMessage();
    if (message != null) {
      print('App opened from terminated state: ${message.messageId}');
      _handleBackgroundMessage(message);
    }
  }

  /// Setup token refresh listener
  void _setupTokenRefreshListener() {
    _messaging.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
      print('FCM Token refreshed: $newToken');
      // TODO: Gửi token mới lên backend
      _sendTokenToBackend(newToken);
    });
  }

  /// Get FCM token
  Future<void> _getFCMToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      if (_fcmToken != null) {
        print('FCM Token: $_fcmToken');
        // TODO: Gửi token lên backend
        _sendTokenToBackend(_fcmToken!);
      }
    } catch (e) {
      print('Could not get FCM token: $e');
      if (Platform.isIOS) {
        print('On iOS simulator, APNS token may not be available');
        print(
          'Token will be retrieved automatically via onTokenRefresh when available',
        );
      }
    }
  }

  /// Send token to backend
  Future<void> _sendTokenToBackend(String token) async {
    // TODO: Implement API call to send token to your backend
    // Example:
    // await dio.post('/api/users/fcm-token', data: {'token': token});
    print('Send FCM token to backend: $token');
  }

  /// Show local notification (for foreground messages)
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'fcm_channel',
      'FCM Notifications',
      channelDescription: 'Notifications from server',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: data?.toString(),
    );
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      print('Subscribed to topic: $topic');
    } catch (e) {
      print('Error subscribing to topic $topic: $e');
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      print('Unsubscribed from topic: $topic');
    } catch (e) {
      print('Error unsubscribing from topic $topic: $e');
    }
  }

  /// Subscribe/unsubscribe based on notification settings
  Future<void> updateTopicSubscriptions(
    app_settings.NotificationSettings settings,
  ) async {
    if (!settings.isFCMEnabled || !settings.isEnabled) {
      // Unsubscribe from all if FCM is disabled
      await _unsubscribeFromAllTopics();
      return;
    }

    // Subscribe/unsubscribe based on preferences
    if (settings.isDailyReminderEnabled) {
      await subscribeToTopic('daily_reminder');
    } else {
      await unsubscribeFromTopic('daily_reminder');
    }

    if (settings.isStreakEnabled) {
      await subscribeToTopic('streak');
    } else {
      await unsubscribeFromTopic('streak');
    }

    if (settings.isAchievementEnabled) {
      await subscribeToTopic('achievement');
    } else {
      await unsubscribeFromTopic('achievement');
    }

    if (settings.isNewContentEnabled) {
      await subscribeToTopic('new_content');
    } else {
      await unsubscribeFromTopic('new_content');
    }

    if (settings.isPracticeEnabled) {
      await subscribeToTopic('practice');
    } else {
      await unsubscribeFromTopic('practice');
    }

    if (settings.isExamEnabled) {
      await subscribeToTopic('exam');
    } else {
      await unsubscribeFromTopic('exam');
    }

    if (settings.isPromotionalEnabled) {
      await subscribeToTopic('promotional');
    } else {
      await unsubscribeFromTopic('promotional');
    }
  }

  /// Unsubscribe from all topics
  Future<void> _unsubscribeFromAllTopics() async {
    final topics = [
      'daily_reminder',
      'streak',
      'achievement',
      'new_content',
      'practice',
      'exam',
      'promotional',
    ];

    for (final topic in topics) {
      await unsubscribeFromTopic(topic);
    }
  }

  /// Delete FCM token
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      _fcmToken = null;
      print('FCM token deleted');
    } catch (e) {
      print('Error deleting FCM token: $e');
    }
  }
}
