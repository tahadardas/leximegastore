import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/notifications/notification_deep_link_resolver.dart';

void main() {
  group('NotificationDeepLinkResolver', () {
    test('opens a canonical product share link inside the app', () {
      final target = NotificationDeepLinkResolver.resolve(
        openMode: 'in_app',
        deepLink: 'https://leximega.store/s/p/40779',
      );

      expect(target?.internalPath, '/product/40779');
      expect(target?.externalUri, isNull);
    });

    test('opens a canonical category share link inside the app', () {
      final target = NotificationDeepLinkResolver.resolve(
        openMode: 'in_app',
        deepLink: 'https://www.leximega.store/s/c/42?source=notification',
      );

      expect(
        target?.internalPath,
        '/categories/42/products?source=notification',
      );
      expect(target?.externalUri, isNull);
    });

    test('normalizes a WooCommerce product URL into an app route', () {
      final target = NotificationDeepLinkResolver.resolve(
        openMode: 'in_app',
        deepLink: 'https://leximega.store/product/sample-product/',
      );

      expect(target?.internalPath, '/product/sample-product');
    });

    test('keeps third-party links external', () {
      final target = NotificationDeepLinkResolver.resolve(
        openMode: 'external',
        deepLink: 'https://example.com/promo',
      );

      expect(target?.internalPath, isNull);
      expect(target?.externalUri, Uri.parse('https://example.com/promo'));
    });

    test('supports numeric product and category dashboard modes', () {
      expect(
        NotificationDeepLinkResolver.resolve(
          openMode: 'product',
          deepLink: '55',
        )?.internalPath,
        '/product/55',
      );
      expect(
        NotificationDeepLinkResolver.resolve(
          openMode: 'category',
          deepLink: '7',
        )?.internalPath,
        '/categories/7/products',
      );
    });
  });
}
