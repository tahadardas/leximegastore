import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/notifications/domain/entities/notification_entity.dart';
import 'package:lexi_mega_store/features/notifications/presentation/widgets/admin_notification_tile.dart';

void main() {
  final notification = NotificationEntity(
    id: 1,
    type: NotificationType.newCodOrder,
    titleAr: 'طلب جديد - الدفع عند الاستلام',
    bodyAr: 'تم إنشاء طلب جديد رقم #40297',
    orderId: 40297,
    isRead: false,
    createdAt: DateTime.utc(2026, 10, 6),
  );

  testWidgets('keeps decision actions visible when the server rejects action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdminNotificationTile(
            notification: notification,
            onDecision: (decision, note) async => false,
          ),
        ),
      ),
    );

    await tester.tap(find.text('قبول'));
    await tester.pumpAndSettle();

    expect(find.text('قبول'), findsOneWidget);
    expect(find.text('رفض'), findsOneWidget);
  });

  testWidgets('hides decision actions only after a successful action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdminNotificationTile(
            notification: notification,
            onDecision: (decision, note) async => true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('قبول'));
    await tester.pumpAndSettle();

    expect(find.text('قبول'), findsNothing);
    expect(find.text('رفض'), findsNothing);
  });
}
