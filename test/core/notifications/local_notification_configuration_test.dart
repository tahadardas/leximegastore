import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:lexi_mega_store/core/notifications/local_notification_configuration.dart';
import 'package:lexi_mega_store/core/notifications/notification_contract.dart';

void main() {
  test('local notifications are configured for Android and iOS', () {
    expect(localNotificationsInitializationSettings.android, isNotNull);
    expect(localNotificationsInitializationSettings.iOS, isNotNull);
    expect(
      localNotificationsInitializationSettings.android!.defaultIcon,
      '@drawable/ic_stat_lexi',
    );
  });

  test('Firebase owns the explicit iOS permission request', () {
    final settings = localNotificationsInitializationSettings.iOS!;

    expect(settings.requestAlertPermission, isFalse);
    expect(settings.requestBadgePermission, isFalse);
    expect(settings.requestSoundPermission, isFalse);
  });

  test('foreground iOS notifications present visibly and with sound', () {
    expect(customerDarwinNotificationDetails.presentAlert, isTrue);
    expect(customerDarwinNotificationDetails.presentBanner, isTrue);
    expect(customerDarwinNotificationDetails.presentList, isTrue);
    expect(customerDarwinNotificationDetails.presentSound, isTrue);
  });

  test(
    'customer Android notifications use a new maximum-importance channel',
    () {
      expect(NotificationChannels.customerAlertsId, 'customer_alerts_v3');
      expect(customerAndroidNotificationChannel.id, 'customer_alerts_v3');
      expect(customerAndroidNotificationChannel.importance, Importance.max);
      expect(customerAndroidNotificationChannel.playSound, isTrue);
      expect(customerAndroidNotificationChannel.enableVibration, isTrue);

      expect(
        customerAndroidNotificationDetails.channelId,
        'customer_alerts_v3',
      );
      expect(customerAndroidNotificationDetails.importance, Importance.max);
      expect(customerAndroidNotificationDetails.priority, Priority.max);
      expect(customerAndroidNotificationDetails.playSound, isTrue);
      expect(customerAndroidNotificationDetails.icon, 'ic_stat_lexi');
    },
  );
}
