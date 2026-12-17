import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/shared/widgets/product_card.dart';

void main() {
  Widget host(Widget child) {
    return MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(child: SizedBox(width: 220, height: 360, child: child)),
        ),
      ),
    );
  }

  testWidgets(
    'ProductCard hides old price and discount badge after sale ends',
    (tester) async {
      await tester.pumpWidget(
        host(
          ProductCard(
            productId: 1,
            name: 'منتج منتهي العرض',
            price: '200 ل.س',
            oldPrice: '250 ل.س',
            discountPercent: 20,
            saleEndDate: DateTime.now().subtract(const Duration(minutes: 1)),
          ),
        ),
      );

      expect(find.text('200 ل.س'), findsOneWidget);
      expect(find.text('250 ل.س'), findsNothing);
      expect(find.text('-20%'), findsNothing);
    },
  );

  testWidgets(
    'ProductCard shows old price and discount badge for active sale',
    (tester) async {
      await tester.pumpWidget(
        host(
          ProductCard(
            productId: 2,
            name: 'منتج عليه عرض',
            price: '200 ل.س',
            oldPrice: '250 ل.س',
            discountPercent: 20,
            saleEndDate: DateTime.now().add(const Duration(hours: 1)),
          ),
        ),
      );

      expect(find.text('200 ل.س'), findsOneWidget);
      expect(find.text('250 ل.س'), findsOneWidget);
      expect(find.text('-20%'), findsOneWidget);
    },
  );

  testWidgets('ProductCard share action invokes its callback', (tester) async {
    var shareCount = 0;
    await tester.pumpWidget(
      host(
        ProductCard(
          productId: 3,
          name: 'منتج قابل للمشاركة',
          price: '200 ل.س',
          onShare: () async => shareCount++,
        ),
      ),
    );

    await tester.tap(find.byTooltip('مشاركة'));
    await tester.pump();

    expect(shareCount, 1);
  });
}
