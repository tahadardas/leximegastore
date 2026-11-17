import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/shared/services/share_service.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ShareService', () {
    test('shares a canonical product deep link', () async {
      String? sharedText;
      final service = ShareService(
        shareText: (text, {subject}) async {
          sharedText = text;
          return const ShareResult('target', ShareResultStatus.success);
        },
      );

      final result = await service.shareProductById(
        productId: 42,
        name: 'منتج تجريبي',
        priceText: '100 ل.س',
      );

      expect(result.status, ShareActionStatus.shared);
      expect(sharedText, contains('https://leximega.store/s/p/42'));
      expect(sharedText, contains('منتج تجريبي'));
    });

    test(
      'copies the text when the platform share API is unavailable',
      () async {
        String? copiedText;
        final service = ShareService(
          shareText: (text, {subject}) async => ShareResult.unavailable,
          clipboardWriter: (text) async => copiedText = text,
        );

        final result = await service.shareProductById(
          productId: 7,
          name: 'حقيبة',
        );

        expect(result.copiedToClipboard, isTrue);
        expect(copiedText, contains('https://leximega.store/s/p/7'));
      },
    );

    test('copies the text when the native share plugin is missing', () async {
      String? copiedText;
      final service = ShareService(
        shareText: (text, {subject}) async {
          throw MissingPluginException('share');
        },
        clipboardWriter: (text) async => copiedText = text,
      );

      final result = await service.shareProductById(productId: 9, name: 'منتج');

      expect(result.copiedToClipboard, isTrue);
      expect(copiedText, contains('/s/p/9'));
    });
  });
}
