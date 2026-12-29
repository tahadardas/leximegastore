import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/orders/domain/entities/order.dart';
import 'package:lexi_mega_store/features/orders/presentation/utils/order_status_labels.dart';

void main() {
  group('normalizeOrderStatus', () {
    test('handles prefixes, underscores and the truncated legacy slug', () {
      expect(normalizeOrderStatus('wc-processing'), 'processing');
      expect(normalizeOrderStatus('Out_For_Delivery'), 'out-for-delivery');
      expect(normalizeOrderStatus('pending-verificat'), 'pending-verification');
    });
  });

  group('canCustomerDecideReceipt', () {
    test('only after the order left the store', () {
      expect(canCustomerDecideReceipt('out-for-delivery'), isTrue);
      expect(canCustomerDecideReceipt('delivered-unpaid'), isTrue);
      expect(canCustomerDecideReceipt('processing'), isFalse);
      expect(canCustomerDecideReceipt('pending-verification'), isFalse);
      expect(canCustomerDecideReceipt('completed'), isFalse);
    });
  });

  group('Order.fromJson', () {
    test('missing date is unknown instead of "now"', () {
      final order = Order.fromJson({'id': 5, 'status': 'processing'});
      expect(order.hasKnownDate, isFalse);
    });

    test('list payload carries item names and totals', () {
      final order = Order.fromJson({
        'id': 7,
        'order_number': '7',
        'status': 'processing',
        'date_created': '2026-11-17T10:00:00+02:00',
        'total': 1500,
        'subtotal': 1200,
        'shipping_cost': 300,
        'item_count': 2,
        'items': [
          {'name': 'Item A', 'qty': 2, 'total': 1200},
        ],
      });
      expect(order.hasKnownDate, isTrue);
      expect(order.items.first.name, 'Item A');
      expect(order.subtotal, 1200);
      expect(order.shippingCost, 300);
      expect(order.resolvedItemCount, 2);
    });
  });
}
