import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/deeplink/share_links.dart';

void main() {
  group('ShareLinks', () {
    test('builds product links through the universal share route', () {
      final uri = ShareLinks.buildProductUri(
        baseUrl: 'https://leximega.store',
        productRef: '123',
      );

      expect(uri.toString(), 'https://leximega.store/s/p/123');
      expect(ShareLinks.parseUri(uri)?.type, ShareLinkTypes.product);
      expect(ShareLinks.parseUri(uri)?.id, '123');
    });

    test('builds and resolves category share links', () {
      final uri = ShareLinks.buildCanonical(
        baseUrl: 'https://leximega.store',
        type: ShareLinkTypes.category,
        id: '42',
      );
      final target = ShareLinks.parseUri(uri);

      expect(uri.toString(), 'https://leximega.store/s/c/42');
      expect(target, isNotNull);
      expect(ShareLinks.resolveInAppPath(target!), '/categories/42/products');
    });
  });
}
