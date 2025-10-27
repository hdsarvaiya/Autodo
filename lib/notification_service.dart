import 'dart:async';
import 'package:flutter_notification_listener/flutter_notification_listener.dart';

class NotificationService {
  static final StreamController<String> _controller = StreamController.broadcast();
  static Stream<String> get onMessage => _controller.stream;

  static Future<void> initialize() async {
    // Check if notification listener is enabled
    final isPermissionGranted = await NotificationsListener.hasPermission;
    if (!isPermissionGranted!) {
      // ❌ requestPermission() does not exist
      // Instead, you must instruct the user to enable it manually
      print("Notification Listener permission not granted. Please enable it in Settings > Notification Access.");
      return;
    }

    // Initialize listener
    NotificationsListener.initialize(callbackHandle: callbackHandle);
    NotificationsListener.startService();
  }

  static void callbackHandle(NotificationEvent event) {
    if (event.packageName == "com.whatsapp" && event.title != null) {
      _controller.add((event.title ?? "") + ": " + (event.text ?? ""));
    }
  }
}
