import 'dart:ui' show Color;

import 'package:bicount/features/notification/data/data_sources/local_datasource/notification_local_datasource.dart';
import 'package:bicount/features/notification/domain/entities/app_notification_entity.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../../../subscription/data/models/subscription.model.dart';

class LocalNotificationDataSourceImpl implements NotificationLocalDataSource {
  LocalNotificationDataSourceImpl(this.plugin);

  final FlutterLocalNotificationsPlugin plugin;

  @override
  Future<void> cancelSubscriptionReminder(String subscriptionId) async {
    await plugin.cancel(id: _subscriptionNotificationId(subscriptionId));
  }

  @override
  Future<void> initialize(
    void Function(AppNotificationEntity notification) onTap,
  ) async {
    tz.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_notification',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestSoundPermission: false,
      requestBadgePermission: false,
    );

    await plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) {
          return;
        }
        onTap(
          AppNotificationEntity.fromPayload(
            payload,
            fallbackSource: AppNotificationSource.localTap,
          ),
        );
      },
    );

    // Create the channel referenced in AndroidManifest so FCM remote
    // notification-field messages land in a properly configured channel
    // (Android 8+ requires the channel to exist before it can be used).
    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'bicount_background',
            'Bicount',
            description: 'Bicount notifications',
            importance: Importance.high,
          ),
        );
  }

  @override
  Future<void> requestPermission() async {
    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  @override
  Future<void> scheduleSubscriptionReminder(
    SubscriptionModel subscription,
  ) async {
    final nextBillingDate = DateTime.tryParse(
      subscription.nextBillingDate,
    )?.toLocal();
    if (nextBillingDate == null) {
      return;
    }

    final scheduledDate = DateTime(
      nextBillingDate.year,
      nextBillingDate.month,
      nextBillingDate.day,
      9,
    );

    if (!scheduledDate.isAfter(DateTime.now())) {
      return;
    }

    final notification = AppNotificationEntity(
      category: AppNotificationCategory.subscriptionDue,
      source: AppNotificationSource.localTap,
      title: subscription.title,
      body:
          'Your subscription of ${subscription.amount.toStringAsFixed(2)} ${subscription.currency} is due today.',
      data: {
        'subscription_id': subscription.subscriptionId ?? subscription.sid,
      },
      route: '/analysis',
    );

    await plugin.zonedSchedule(
      id: _subscriptionNotificationId(
        subscription.subscriptionId ?? subscription.sid,
      ),
      title: notification.title,
      body: notification.body,
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'subscription_reminders',
          'Subscription reminders',
          channelDescription: 'Reminders for upcoming subscription charges',
          importance: Importance.high,
          priority: Priority.high,
          color: const Color(0xFF132318),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: notification.encodePayload(),
    );
  }

  @override
  Future<void> showForegroundNotification(
    AppNotificationEntity notification,
  ) async {
    await plugin.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'bicount_foreground',
          'Bicount live events',
          channelDescription: 'Foreground alerts for Bicount activity',
          importance: Importance.max,
          priority: Priority.high,
          color: const Color(0xFF132318),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: notification.encodePayload(),
    );
  }

  int _subscriptionNotificationId(String subscriptionId) {
    return subscriptionId.hashCode & 0x7fffffff;
  }
}
