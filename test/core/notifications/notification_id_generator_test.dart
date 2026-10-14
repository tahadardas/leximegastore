import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/notifications/notification_id_generator.dart';

void main() {
  test('generates distinct Android notification ids in the same instant', () {
    final generator = NotificationIdGenerator();
    final now = DateTime.utc(2026, 10, 7, 10, 30);

    final first = generator.next(now: now);
    final second = generator.next(now: now);

    expect(second, isNot(first));
    expect(first, inInclusiveRange(1, 0x7fffffff));
    expect(second, inInclusiveRange(1, 0x7fffffff));
  });
}
