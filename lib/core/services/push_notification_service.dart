import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'notifications/notification_helper.dart';

class PushNotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  /// Initialize FCM and request permissions.
  Future<void> initialize() async {
    // 1. Request Permission (iOS/Android 13+)
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted notification permission');
    }

    // 2. Subscribe to Global Announcements Topic
    // Uses platform-specific helper (no-op on Web)
    await subscribeToTopic('aimlsystems_announcements');

    // 3. Configure Platform-Specific Notifications
    await initializeNotifications();

    // 4. Listen for Foreground Messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showLocalNotification(message);
    });
  }
}
