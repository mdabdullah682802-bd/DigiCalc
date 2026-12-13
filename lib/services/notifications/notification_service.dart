import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../firebase/firebase_config.dart';

/// Handles Firebase Cloud Messaging initialization when Firebase is active.
class NotificationService {
  const NotificationService();

  Future<String?> initializeAndGetToken() async {
    if (!FirebaseConfig.isFirebaseAvailable) {
      return null;
    }
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      return await messaging.getToken();
    } catch (e) {
      debugPrint('FCM init skipped: $e');
      return null;
    }
  }
}
