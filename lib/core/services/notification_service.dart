import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth_service.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: 'aimlsystems-app-db',
  );

  static const String notificationsCollection = 'aimlsystems_notifications';

  /// Sends a global notification to all users.
  Future<void> sendNotification({
    required String title,
    required String body,
    required String sentBy,
  }) async {
    await _firestore.collection(notificationsCollection).add({
      'title': title,
      'body': body,
      'sent_by': sentBy,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// Listens for new notifications.
  Stream<QuerySnapshot> get notificationsStream {
    return _firestore
        .collection(notificationsCollection)
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots();
  }
}
