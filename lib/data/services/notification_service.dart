import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models/app_models.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  void Function(String postId)? onNotificationTap;

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
    } catch (_) {
      // Fallback to UTC if timezone lookup fails
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          onNotificationTap?.call(payload);
        }
      },
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();

    _initialized = true;
  }

  Future<void> syncScheduledPosts(
    List<ThreadPost> posts,
    StudioSettings settings,
  ) async {
    if (!_initialized) {
      await initialize();
    }

    try {
      await _plugin.cancelAll();
      final now = DateTime.now();

      for (final post in posts) {
        if (post.status != PostStatus.scheduled || post.scheduledAt == null) {
          continue;
        }
        final target = post.scheduledAt!;
        if (!target.isAfter(now)) continue;

        final location = tz.local;
        final tzDate = tz.TZDateTime.from(target, location);
        final notifId = post.id.hashCode & 0x7FFFFFFF;

        await _plugin.zonedSchedule(
          id: notifId,
          scheduledDate: tzDate,
          title: 'Đến giờ đăng Threads ${settings.formattedTime} • ${settings.handle}',
          body: post.cardTitle,
          payload: post.id,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'bsngoc_threads_schedule',
              'Lịch hẹn đăng Threads 22:00',
              channelDescription:
                  'Nhắc nhở đúng 22:00 mỗi 3 ngày để mở app copy và đăng bài lên Threads',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Notification sync skipped: $e');
    }
  }

  Future<void> sendTestReminder(StudioSettings settings) async {
    if (!_initialized) {
      await initialize();
    }
    await _plugin.show(
      id: 9992200,
      title: 'Nhắc lịch mẫu ${settings.formattedTime} • ${settings.handle}',
      body: 'Thông báo nhắc đăng bài 22:00 đã hoạt động sẵn sàng trên máy của bạn!',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'bsngoc_threads_schedule',
          'Lịch hẹn đăng Threads 22:00',
          channelDescription:
              'Nhắc nhở đúng 22:00 mỗi 3 ngày để mở app copy và đăng bài lên Threads',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
