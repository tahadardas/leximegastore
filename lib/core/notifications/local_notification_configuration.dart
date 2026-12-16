import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'notification_contract.dart';

const localNotificationsInitializationSettings = InitializationSettings(
  android: AndroidInitializationSettings('@drawable/ic_stat_lexi'),
  iOS: DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  ),
);

const customerAndroidNotificationChannel = AndroidNotificationChannel(
  NotificationChannels.customerAlertsId,
  'Customer Alerts',
  description: 'Order updates and important store notifications.',
  importance: Importance.max,
  playSound: true,
  enableVibration: true,
);

const customerAndroidNotificationDetails = AndroidNotificationDetails(
  NotificationChannels.customerAlertsId,
  'Customer Alerts',
  icon: 'ic_stat_lexi',
  channelDescription: 'Order updates and important store notifications.',
  importance: Importance.max,
  priority: Priority.max,
  category: AndroidNotificationCategory.message,
  visibility: NotificationVisibility.public,
  playSound: true,
  enableVibration: true,
);

const customerDarwinNotificationDetails = DarwinNotificationDetails(
  presentAlert: true,
  presentBadge: true,
  presentSound: true,
  presentBanner: true,
  presentList: true,
);

const courierDarwinNotificationDetails = DarwinNotificationDetails(
  presentAlert: true,
  presentBadge: true,
  presentSound: true,
  presentBanner: true,
  presentList: true,
  interruptionLevel: InterruptionLevel.timeSensitive,
);
