import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/notifications/domain/entities/notification_entity.dart';

void main() {
  group('NotificationType', () {
    test('maps every actionable admin order notification type', () {
      expect(
        NotificationType.fromString('order_created'),
        NotificationType.orderCreated,
      );
      expect(
        NotificationType.fromString('new_cod_order'),
        NotificationType.newCodOrder,
      );
      expect(
        NotificationType.fromString('shamcash_proof_uploaded'),
        NotificationType.shamCashProofUploaded,
      );

      expect(NotificationType.orderCreated.supportsAdminDecision, isTrue);
      expect(NotificationType.newCodOrder.supportsAdminDecision, isTrue);
      expect(
        NotificationType.shamCashProofUploaded.supportsAdminDecision,
        isTrue,
      );
      expect(NotificationType.orderApproved.supportsAdminDecision, isFalse);
    });
  });
}
