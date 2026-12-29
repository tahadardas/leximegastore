import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/search/search_api.dart';

SearchSuggestionProduct product({int? from, int? to}) {
  return SearchSuggestionProduct.fromJson({
    'id': 1,
    'name': 'x',
    'price': 2040,
    'sale_price': 2040,
    'regular_price': 2400,
    'in_stock': true,
    'date_on_sale_from': ?from,
    'date_on_sale_to': ?to,
  });
}

void main() {
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

  test('active sale shows the discount', () {
    expect(product(from: now - 3600, to: now + 3600).hasDiscount, isTrue);
    expect(product().hasDiscount, isTrue);
  });

  test('expired sale window hides the discount', () {
    expect(product(from: now - 7200, to: now - 3600).hasDiscount, isFalse);
  });

  test('sale that has not started yet hides the discount', () {
    expect(product(from: now + 3600, to: now + 7200).hasDiscount, isFalse);
  });
}
