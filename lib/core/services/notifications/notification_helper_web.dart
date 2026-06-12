import 'package:firebase_messaging/firebase_messaging.dart';

Future<void> initializeNotifications() async {
  // No-op for Web
}

Future<void> subscribeToTopic(String topic) async {
  // Topic subscription skipped on Web (unsupported)
}

void showLocalNotification(RemoteMessage message) {
  // No-op for Web
}
