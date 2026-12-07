import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// Background handlers must be top-level (or static) and kept from being
// tree-shaken in release builds.
@pragma('vm:entry-point')
Future<void> _backgroundHandler(RemoteMessage message) async {
  // Data-only messages have no notification payload.
  debugPrint('Background message: ${message.notification?.body}');
}

class NotificationService {
  /// Call after Firebase.initializeApp (done in main).
  static Future<void> initialize() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('Notification permission: ${settings.authorizationStatus}');

    FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
  }
}
