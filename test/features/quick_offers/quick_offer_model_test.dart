import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/quick_offers/data/models/quick_offer_model.dart';

void main() {
  group('QuickOfferModel', () {
    Map<String, dynamic> baseJson({
      double regularPrice = 100,
      double salePrice = 90,
      String discountType = 'percentage',
      double discountValue = 99,
      dynamic startsAt = '2026-05-25T10:00:00+00:00',
      dynamic endsAt = '2026-05-25T12:00:00+00:00',
    }) {
      return <String, dynamic>{
        'id': 1,
        'product_id': 10,
        'product_name': 'Test',
        'product_sku': 'SKU-1',
        'image_url': '',
        'regular_price': regularPrice,
        'sale_price': salePrice,
        'discount_type': discountType,
        'discount_value': discountValue,
        'starts_at': startsAt,
        'ends_at': endsAt,
        'is_active': true,
        'status': 'active',
        'priority': 0,
        'stock_scope': 'all',
        'created_by': 1,
        'source': 'admin_app',
      };
    }

    test('computes percent from prices instead of trusting discount_value', () {
      final offer = QuickOfferModel.fromJson(baseJson());

      expect(offer.discountPercent, 10);
      expect(offer.discountAmount, 10);
      expect(offer.hasConsistentDiscount, isFalse);
    });

    test('accepts consistent fixed discount value', () {
      final offer = QuickOfferModel.fromJson(
        baseJson(discountType: 'fixed', discountValue: 10),
      );

      expect(offer.discountPercent, 10);
      expect(offer.discountAmount, 10);
      expect(offer.hasConsistentDiscount, isTrue);
    });

    test('parses critical dates as UTC from ISO, MySQL, and epoch seconds', () {
      final iso = QuickOfferModel.fromJson(baseJson());
      final mysql = QuickOfferModel.fromJson(
        baseJson(
          startsAt: '2026-05-25 10:00:00',
          endsAt: '2026-05-25 12:00:00',
        ),
      );
      final epoch = QuickOfferModel.fromJson(
        baseJson(startsAt: 1780048800, endsAt: 1780056000),
      );

      expect(iso.startsAt.isUtc, isTrue);
      expect(mysql.startsAt.isUtc, isTrue);
      expect(epoch.startsAt.isUtc, isTrue);
      expect(mysql.startsAt.toIso8601String(), '2026-05-25T10:00:00.000Z');
    });

    test('does not reject offer when optional created_at is missing', () {
      final json = baseJson();
      json.remove('created_at');
      json.remove('updated_at');

      final offer = QuickOfferModel.fromJson(json);

      expect(offer.createdAt, offer.startsAt);
      expect(offer.updatedAt, offer.startsAt);
    });
  });
}
