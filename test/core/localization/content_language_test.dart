import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/cache/cache_policy.dart';
import 'package:lexi_mega_store/core/localization/app_locale_controller.dart';
import 'package:lexi_mega_store/core/localization/content_language.dart';

void main() {
  tearDown(() => AppLocaleController.current = const Locale('ar'));

  ContentRequestContext ctx(String code) =>
      ContentRequestContext(languageCode: code, generation: 0);

  test('Arabic and English are both explicit in requests and cache keys', () {
    expect(ContentLanguage.queryFor('/lexi/v1/products', context: ctx('ar')), {
      'lang': 'ar',
    });
    expect(ContentLanguage.queryFor('/lexi/v1/products', context: ctx('en')), {
      'lang': 'en',
    });
    expect(
      CachePolicy.key(CacheKey.productDetails, language: 'ar', suffix: 'id_7'),
      'catalog:v3:ar:productDetails:id_7',
    );
    expect(
      CachePolicy.key(CacheKey.productDetails, language: 'en', suffix: 'id_7'),
      'catalog:v3:en:productDetails:id_7',
    );
    expect(
      CachePolicy.key(CacheKey.homeProducts, language: 'en'),
      'catalog:v3:en:homeProducts',
    );
  });

  test('the language of a key is read back from its namespace', () {
    expect(CachePolicy.languageOfKey('catalog:v3:en:homeProducts'), 'en');
    expect(CachePolicy.languageOfKey('catalog:v3:ar:categoriesList'), 'ar');
    expect(CachePolicy.languageOfKey('homeProducts@en2'), isNull);
    expect(CachePolicy.languageOfKey('catalog:v3:fr:homeProducts'), isNull);
  });

  test('content routes carry lang; checkout and payment never do', () {
    final en = ctx('en');
    expect(ContentLanguage.queryFor('/lexi/v1/products/12', context: en), {
      'lang': 'en',
    });
    expect(
      ContentLanguage.queryFor('/lexi/v1/checkout/create', context: en),
      isEmpty,
    );
    expect(
      ContentLanguage.queryFor('/lexi/v1/payments/shamcash/proof', context: en),
      isEmpty,
    );
    expect(ContentLanguage.queryFor('/lexi/v1/orders/5', context: en), isEmpty);
  });

  test('the captured context is immutable and goes stale on a change', () {
    AppLocaleController.current = const Locale('ar');
    final first = ContentLanguage.capture();
    expect(first.languageCode, 'ar');
    expect(first.isCurrent, isTrue);

    ContentLanguage.markLanguageChanged();
    AppLocaleController.current = const Locale('en');
    final second = ContentLanguage.capture();

    expect(first.languageCode, 'ar', reason: 'a snapshot never changes');
    expect(first.isCurrent, isFalse);
    expect(second.languageCode, 'en');
    expect(second.isCurrent, isTrue);

    // ar -> en -> ar: the first generation stays stale although the
    // language is Arabic again.
    ContentLanguage.markLanguageChanged();
    AppLocaleController.current = const Locale('ar');
    final third = ContentLanguage.capture();
    expect(third.languageCode, first.languageCode);
    expect(first.isCurrent, isFalse);
    expect(third.isCurrent, isTrue);
    expect(third.generation, greaterThan(first.generation));
  });
}
