import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/product/domain/entities/product_entity.dart';

void main() {
  ProductEntity product({
    required DateTime? saleEndDate,
    DateTime? saleStartDate,
    double price = 100,
    double regularPrice = 200,
    double? salePrice = 100,
    bool inStock = true,
  }) {
    return ProductEntity(
      id: 1,
      name: 'منتج عرض',
      price: price,
      regularPrice: regularPrice,
      salePrice: salePrice,
      saleStartDate: saleStartDate,
      saleEndDate: saleEndDate,
      inStock: inStock,
    );
  }

  group('ProductEntity sale state', () {
    test('1. salePrice null => hasDiscount false', () {
      final item = product(
        salePrice: null,
        saleEndDate: DateTime.now().add(const Duration(hours: 1)),
      );

      expect(item.isSaleActive, isFalse);
      expect(item.hasDiscount, isFalse);
      expect(item.effectivePrice, 200);
    });

    test('2. salePrice >= regularPrice => hasDiscount false', () {
      final item = product(
        salePrice: 200,
        regularPrice: 200,
        saleEndDate: DateTime.now().add(const Duration(hours: 1)),
      );

      expect(item.isSaleActive, isFalse);
      expect(item.hasDiscount, isFalse);
      expect(item.effectivePrice, 200);
    });

    test(
      '3. saleStartDate future => isSaleScheduled true and isSaleActive false',
      () {
        final item = product(
          saleStartDate: DateTime.now().add(const Duration(hours: 1)),
          saleEndDate: DateTime.now().add(const Duration(hours: 2)),
        );

        expect(item.isSaleScheduled, isTrue);
        expect(item.isSaleActive, isFalse);
        expect(item.isSaleExpired, isFalse);
        expect(item.hasDiscount, isFalse);
        expect(item.effectivePrice, 200);
      },
    );

    test(
      '4. saleStartDate past and saleEndDate future => isSaleActive true',
      () {
        final item = product(
          saleStartDate: DateTime.now().subtract(const Duration(hours: 1)),
          saleEndDate: DateTime.now().add(const Duration(hours: 1)),
        );

        expect(item.isSaleScheduled, isFalse);
        expect(item.isSaleActive, isTrue);
        expect(item.isSaleExpired, isFalse);
        expect(item.hasDiscount, isTrue);
        expect(item.discountPercentage, 50);
        expect(item.effectivePrice, 100);
      },
    );

    test(
      '5. saleEndDate past => isSaleExpired true and isSaleActive false',
      () {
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
      },
    );

    test(
      '6. saleEndDate null and valid salePrice => active if start is past or null',
      () {
        final itemNullStart = product(saleStartDate: null, saleEndDate: null);
        expect(itemNullStart.isSaleActive, isTrue);
        expect(itemNullStart.hasDiscount, isTrue);
        expect(itemNullStart.effectivePrice, 100);

        final itemPastStart = product(
          saleStartDate: DateTime.now().subtract(const Duration(hours: 1)),
          saleEndDate: null,
        );
        expect(itemPastStart.isSaleActive, isTrue);
        expect(itemPastStart.hasDiscount, isTrue);
        expect(itemPastStart.effectivePrice, 100);
      },
    );

    test('7. effectivePrice returns salePrice only when isSaleActive', () {
      final itemActive = product(
        saleStartDate: DateTime.now().subtract(const Duration(hours: 1)),
        saleEndDate: DateTime.now().add(const Duration(hours: 1)),
      );
      expect(itemActive.effectivePrice, 100);

      final itemInactive = product(
        saleStartDate: DateTime.now().add(const Duration(hours: 1)),
        saleEndDate: DateTime.now().add(const Duration(hours: 2)),
      );
      expect(itemInactive.effectivePrice, 200);
    });

    test('8. out of stock item keeps its active sale pricing', () {
      final item = product(
        saleStartDate: DateTime.now().subtract(const Duration(hours: 1)),
        saleEndDate: DateTime.now().add(const Duration(hours: 1)),
        inStock: false,
      );

      expect(item.isSaleActive, isTrue);
      expect(item.hasDiscount, isTrue);
      expect(item.discountPercentage, 50);
      expect(item.effectivePrice, 100);
    });
  });
}
