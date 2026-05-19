import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/product/domain/entities/product_entity.dart';

void main() {
  ProductEntity product({
    required DateTime? saleEndDate,
    double price = 100,
    double regularPrice = 200,
    double? salePrice = 100,
  }) {
    return ProductEntity(
      id: 1,
      name: 'منتج عرض',
      price: price,
      regularPrice: regularPrice,
      salePrice: salePrice,
      saleEndDate: saleEndDate,
    );
  }

  group('ProductEntity sale state', () {
    test('expired timed sale is not treated as a discount', () {
      final item = product(
        saleEndDate: DateTime.now().subtract(const Duration(minutes: 1)),
      );

      expect(item.hasSaleEndDate, isTrue);
      expect(item.isSaleExpired, isTrue);
      expect(item.isSaleActive, isFalse);
      expect(item.hasDiscount, isFalse);
      expect(item.discountPercentage, 0);
      expect(item.savingsAmount, 0);
      expect(item.effectivePrice, 200);
    });

    test('future timed sale is active', () {
      final item = product(
        saleEndDate: DateTime.now().add(const Duration(hours: 1)),
      );

      expect(item.isSaleExpired, isFalse);
      expect(item.isSaleActive, isTrue);
      expect(item.hasDiscount, isTrue);
      expect(item.discountPercentage, 50);
      expect(item.savingsAmount, 100);
      expect(item.effectivePrice, 100);
    });

    test('sale without end date remains a normal open discount', () {
      final item = product(saleEndDate: null);

      expect(item.hasSaleEndDate, isFalse);
      expect(item.isSaleExpired, isFalse);
      expect(item.isSaleActive, isTrue);
      expect(item.hasDiscount, isTrue);
      expect(item.discountPercentage, 50);
      expect(item.effectivePrice, 100);
    });
  });
}
