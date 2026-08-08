import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/notifications/local_notification_configuration.dart';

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
}
