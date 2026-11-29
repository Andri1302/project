import 'package:firebase_database/firebase_database.dart';

import 'firebase_service.dart';

class DatabaseNotifications {
  static Future<void> forUser(
    String userId, {
    required String title,
    required String message,
    required String type,
    String? recordId,
  }) async {
    final ref = FirebaseService.database.ref('users/$userId/notifications').push();
    await ref.set({
      'title': title,
      'message': message,
      'type': type,
      'recordId': recordId,
      'isRead': false,
      'createdAt': ServerValue.timestamp,
    });
  }

  static Future<void> forAdmin({
    required String senderUid,
    required String title,
    required String message,
    required String type,
    String? recordId,
  }) async {
    final ref = FirebaseService.database
        .ref('admin_notifications/$senderUid')
        .push();
    await ref.set({
      'title': title,
      'message': message,
      'type': type,
      'recordId': recordId,
      'isRead': false,
      'createdAt': ServerValue.timestamp,
    });
  }
}
