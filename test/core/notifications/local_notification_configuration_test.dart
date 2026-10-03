import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:lexi_mega_store/core/notifications/local_notification_configuration.dart';
import 'package:lexi_mega_store/core/notifications/notification_contract.dart';

void main() {
  test('local notifications are configured for Android and iOS', () {
    expect(localNotificationsInitializationSettings.android, isNotNull);
    expect(localNotificationsInitializationSettings.iOS, isNotNull);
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

  test('customer Android notifications use a new high-importance channel', () {
    expect(NotificationChannels.customerAlertsId, 'customer_alerts_v2');
    expect(customerAndroidNotificationChannel.id, 'customer_alerts_v2');
    expect(customerAndroidNotificationChannel.importance, Importance.high);
    expect(customerAndroidNotificationChannel.playSound, isTrue);
    expect(customerAndroidNotificationChannel.enableVibration, isTrue);

    expect(customerAndroidNotificationDetails.channelId, 'customer_alerts_v2');
    expect(customerAndroidNotificationDetails.importance, Importance.high);
    expect(customerAndroidNotificationDetails.priority, Priority.high);
    expect(customerAndroidNotificationDetails.playSound, isTrue);
  });
}
