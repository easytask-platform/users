import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import 'package:users/controllers/notifications_controller.dart';

/// The backend sends data-only FCM messages (notificationId, taskId, title,
/// body), so nothing is displayed automatically — this file renders every
/// notification via flutter_local_notifications and routes taps to the task.
///
/// Display paths:
/// - foreground: [FirebaseMessaging.onMessage] → local heads-up + badge bump
/// - background/terminated: [firebaseMessagingBackgroundHandler] (separate
///   isolate) → local notification
/// Tap paths:
/// - app alive: the plugin's response callback → /task-details
/// - app launched by a tap: launch details are stashed as [pendingTaskId]
///   and consumed by the splash screen after bootstrap picks a route.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await PushMessages.showLocalNotification(message);
}

class PushMessages {
  PushMessages._();

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'easytask_alerts',
    'Task alerts',
    description: 'Task assignments, comments, and status updates',
    importance: Importance.high,
  );

  /// Set when the app was launched by tapping a notification (terminated
  /// state); the splash screen consumes it after routing.
  static String? pendingTaskId;

  /// Call once from main() after Firebase.initializeApp().
  static Future<void> init() async {
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _openTask(response.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // Foreground: heads-up banner + unread badge refresh.
    FirebaseMessaging.onMessage.listen((message) {
      showLocalNotification(message);
      if (Get.isRegistered<NotificationsController>()) {
        Get.find<NotificationsController>().refreshUnreadCount();
      }
    });

    // Tap on a system-displayed FCM notification while backgrounded.
    FirebaseMessaging.onMessageOpenedApp
        .listen((message) => _openTask(message.data['taskId']));

    // Launched from terminated state — stash the target for the splash screen.
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    final launch = await _local.getNotificationAppLaunchDetails();
    pendingTaskId = initial?.data['taskId'] ??
        ((launch?.didNotificationLaunchApp ?? false)
            ? launch!.notificationResponse?.payload
            : null);
  }

  /// Also runs in the background isolate, where init() has not been called;
  /// the channel already exists (created on first app run) and show() alone
  /// is safe there.
  static Future<void> showLocalNotification(RemoteMessage message) async {
    final title = message.data['title'] ?? message.notification?.title;
    final body = message.data['body'] ?? message.notification?.body;
    if (title == null && body == null) return;
    try {
      await _local.show(
        id: message.data['notificationId']?.hashCode ??
            message.messageId.hashCode,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        payload: message.data['taskId'],
      );
    } catch (e) {
      debugPrint('Push: failed to display notification: $e');
    }
  }

  static void _openTask(String? taskId) {
    if (taskId == null || taskId.isEmpty) return;
    Get.toNamed('/task-details', arguments: {'taskId': taskId});
  }

  /// Returns and clears the launch target, if any.
  static String? takePendingTaskId() {
    final id = pendingTaskId;
    pendingTaskId = null;
    return id;
  }
}
