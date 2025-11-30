import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:flutter_notification_listener/flutter_notification_listener.dart';

@pragma('vm:entry-point')
class NotificationService {
  static final StreamController<String> _controller = StreamController.broadcast();
  static Stream<String> get onMessage => _controller.stream;
  static ReceivePort? _port;

  static Future<void> initialize() async {
    if (!Platform.isAndroid) return;

    // Check if notification listener is enabled
    final isPermissionGranted = await NotificationsListener.hasPermission;
    if (!isPermissionGranted!) {
      print("NotificationService: Permission not granted. Opening settings...");
      await NotificationsListener.openPermissionSettings();
      return;
    }

    // Register port to receive events from background isolate
    print("NotificationService: Registering isolate port...");
    _port = ReceivePort();
    IsolateNameServer.removePortNameMapping("notification_port");
    final res = IsolateNameServer.registerPortWithName(_port!.sendPort, "notification_port");
    print("NotificationService: Port registered: $res");
    
    _port!.listen((message) {
      print("NotificationService: Received message from isolate: $message");
      if (message is Map) {
         final packageName = message['packageName'] as String?;
         final title = message['title'] as String?;
         final text = message['text'] as String?;
         
         print("NotificationService: Event package: $packageName, Title: $title");
         
         if (packageName == "com.whatsapp" && title != null) {
            print("NotificationService: WhatsApp message detected! Adding to controller...");
            _controller.add((title ?? "") + ": " + (text ?? ""));
            print("NotificationService: Added to controller.");
         } else {
            print("NotificationService: Ignoring package: $packageName");
         }
      } else {
        print("NotificationService: Received unexpected message type: ${message.runtimeType}");
      }
    });

    // Initialize listener
    print("NotificationService: Stopping service to ensure fresh start...");
    try {
      await NotificationsListener.stopService();
    } catch (e) {
      print("NotificationService: Error stopping service: $e");
    }

    print("NotificationService: Initializing listener...");
    await NotificationsListener.initialize(callbackHandle: _callback);
    print("NotificationService: Starting service...");
    await NotificationsListener.startService();
    print("NotificationService: Service started.");
  }

  // Static callback for background isolate
  @pragma('vm:entry-point')
  static void _callback(NotificationEvent event) {
    print("NotificationService: Callback triggered for ${event.packageName}");
    final SendPort? send = IsolateNameServer.lookupPortByName("notification_port");
    if (send != null) {
      final data = {
        'packageName': event.packageName,
        'title': event.title,
        'text': event.text,
      };
      send.send(data);
    } else {
      print("NotificationService: ERROR - Could not find 'notification_port'");
    }
  }

  // Method to simulate a message for testing
  static void simulateMessage(String message) {
    print("NotificationService: Simulating message: $message");
    _controller.add(message);
  }
}
