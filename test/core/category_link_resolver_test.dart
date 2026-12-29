import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/notifications/category_link_resolver.dart';
import 'package:lexi_mega_store/features/categories/domain/entities/category_entity.dart';

void main() {
  const categories = [
    CategoryEntity(id: 33, name: 'Stationery', slug: 'stationery'),
    CategoryEntity(id: 41, name: 'Rubber', slug: '%d9%85%d8%b7%d8%a7%d8%b7'),
  ];

  test('plain ids', () {
    expect(CategoryLinkResolver.resolve('33', categories), 33);
    expect(CategoryLinkResolver.resolve(' 7 ', categories), 7);
    expect(CategoryLinkResolver.resolve('0', categories), isNull);
  });

  test('share links and in-app paths', () {
    expect(
      CategoryLinkResolver.resolve('https://leximega.store/s/c/33', categories),
      33,
    );
    expect(
      CategoryLinkResolver.resolve('/categories/12/products', categories),
      12,
    );
  });

  test('store category urls are matched by slug', () {
    expect(
      CategoryLinkResolver.resolve(
        'https://leximega.store/product-category/office/stationery/',
        categories,
      ),
      33,
    );
    expect(
      CategoryLinkResolver.resolve(
        'https://leximega.store/product-category/%D9%85%D8%B7%D8%A7%D8%B7/',
        categories,
      ),
      41,
    );
  });

  test('unknown input returns null', () {
    expect(CategoryLinkResolver.resolve('hello', categories), isNull);
    expect(
      CategoryLinkResolver.resolve(
        'https://leximega.store/product-category/nope/',
        categories,
      ),
      isNull,
    );
  });
}
