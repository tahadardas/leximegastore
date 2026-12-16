import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/cache/cache_policy.dart';
import 'package:lexi_mega_store/core/localization/app_locale_controller.dart';
import 'package:lexi_mega_store/core/localization/content_language.dart';

void main() {
  tearDown(() => AppLocaleController.current = const Locale('ar'));

  test('Arabic keeps existing requests and cache keys unchanged', () {
    AppLocaleController.current = const Locale('ar');

    expect(ContentLanguage.queryFor('/lexi/v1/products'), isEmpty);
    expect(
      CachePolicy.key(CacheKey.values.first, suffix: '7'),
      '${CacheKey.values.first.name}:7',
    );
  });

  test('English adds lang to content routes and separates caches', () {
    AppLocaleController.current = const Locale('en');

    expect(ContentLanguage.queryFor('/lexi/v1/products'), {'lang': 'en'});
    expect(ContentLanguage.queryFor('/lexi/v1/products/12'), {'lang': 'en'});
    expect(
      CachePolicy.key(CacheKey.values.first),
      '${CacheKey.values.first.name}@en2',
    );
  });

  test('English never adds lang to checkout or payment requests', () {
    AppLocaleController.current = const Locale('en');

    expect(ContentLanguage.queryFor('/lexi/v1/checkout/create'), isEmpty);
    expect(
      ContentLanguage.queryFor('/lexi/v1/payments/shamcash/proof'),
      isEmpty,
    );
    expect(ContentLanguage.queryFor('/lexi/v1/orders/5'), isEmpty);
  });
}
