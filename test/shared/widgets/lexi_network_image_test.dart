import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/shared/widgets/lexi_network_image.dart';
import 'package:lexi_mega_store/ui/widgets/lexi_image.dart';

void main() {
  testWidgets('derives decode size from bounded layout constraints', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(devicePixelRatio: 2),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 120,
              height: 80,
              child: LexiNetworkImage(
                imageUrl: 'https://example.com/product.jpg',
              ),
            ),
          ),
        ),
      ),
    );

    final image = tester.widget<LexiImage>(find.byType(LexiImage));
    expect(image.memCacheWidth, 240);
    expect(image.memCacheHeight, 160);
  });

  testWidgets('caps very large decode dimensions', (tester) async {
    tester.view.physicalSize = const Size(2400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(devicePixelRatio: 3),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 1200,
              height: 900,
              child: LexiNetworkImage(
                imageUrl: 'https://example.com/banner.jpg',
              ),
            ),
          ),
        ),
      ),
    );

    final image = tester.widget<LexiImage>(find.byType(LexiImage));
    expect(image.memCacheWidth, 2048);
    expect(image.memCacheHeight, 2048);
  });
}
