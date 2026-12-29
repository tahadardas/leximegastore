import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/analytics/event_tracker.dart';
import 'package:lexi_mega_store/core/localization/app_locale_controller.dart';
import 'package:lexi_mega_store/core/localization/content_language.dart';
import 'package:lexi_mega_store/features/categories/domain/entities/category_entity.dart';
import 'package:lexi_mega_store/features/categories/domain/repositories/category_repository.dart';
import 'package:lexi_mega_store/features/categories/presentation/controllers/categories_controller.dart';
import 'package:lexi_mega_store/features/product/domain/entities/product_entity.dart';
import 'package:lexi_mega_store/features/product/domain/repositories/product_repository.dart';
import 'package:lexi_mega_store/features/product/presentation/controllers/products_controller.dart';
import 'package:lexi_mega_store/features/search/search_api.dart';
import 'package:lexi_mega_store/features/search/search_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Categories implements CategoryRepository {
  final List<String> asked = <String>[];

  @override
  Future<List<CategoryEntity>> getCategories({bool preferCache = true}) async {
    final lang = ContentLanguage.capture().languageCode;
    asked.add(lang);
    return <CategoryEntity>[CategoryEntity(id: 1, name: 'cat-$lang')];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ProductEntity _product(String name) =>
    ProductEntity(id: 1, name: name, price: 1, regularPrice: 1);

/// Answers in the language captured when asked; can hold an answer back.
class _Products implements ProductRepository {
  final List<String> asked = <String>[];
  final List<int?> categories = <int?>[];
  final Map<String, Completer<void>> gates = <String, Completer<void>>{};

  @override
  Future<ProductListResult> fetchProducts({
    int page = 1,
    int perPage = 20,
    String? search,
    int? categoryId,
    int? brandId,
    String? brandName,
    String? sort,
    bool preferCache = true,
  }) async {
    final lang = ContentLanguage.capture().languageCode;
    asked.add(lang);
    categories.add(categoryId);
    final gate = gates[lang];
    if (gate != null) await gate.future;
    return ProductListResult(
      products: <ProductEntity>[_product('p-$lang')],
      total: 1,
      totalPages: 1,
    );
  }

  @override
  Future<ProductListResult> getProducts({
    int page = 1,
    int perPage = 20,
    String? search,
    int? categoryId,
    int? brandId,
    String? brandName,
    String? sort,
    bool preferCache = true,
  }) => fetchProducts(
    page: page,
    categoryId: categoryId,
    brandId: brandId,
    sort: sort,
    search: search,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoTracker implements AppEventTracker {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _Search implements SearchApi {
  final List<String> searched = <String>[];
  int trending = 0;

  @override
  Future<SearchResultsPage> search({
    required String query,
    int page = 1,
    int perPage = 20,
    String? sort,
    double? minPrice,
    double? maxPrice,
    bool? inStock,
    int? categoryId,
    CancelToken? cancelToken,
  }) async {
    final lang = ContentLanguage.capture().languageCode;
    searched.add('$query|$lang');
    return SearchResultsPage(
      items: <ProductEntity>[_product('r-$lang')],
      page: 1,
      perPage: perPage,
      total: 1,
      totalPages: 1,
    );
  }

  @override
  Future<List<String>> getTrendingSearches({
    int limit = 10,
    CancelToken? cancelToken,
  }) async {
    trending++;
    return <String>['trend-${ContentLanguage.capture().languageCode}'];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppLocaleController.current = const Locale('ar');
  });
  tearDown(() => AppLocaleController.current = const Locale('ar'));

  Future<void> switchTo(ProviderContainer c, String code) =>
      c.read(appLocaleProvider.notifier).setLanguageCode(code);

  test(
    '10. categories refresh by themselves when the language changes',
    () async {
      final repo = _Categories();
      final c = ProviderContainer(
        overrides: [categoryRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      c.listen(categoriesControllerProvider, (_, _) {});

      expect(
        (await c.read(categoriesControllerProvider.future)).single.name,
        'cat-ar',
      );

      await switchTo(c, 'en');
      expect(
        (await c.read(categoriesControllerProvider.future)).single.name,
        'cat-en',
      );
      expect(repo.asked, <String>['ar', 'en']);
    },
  );

  test(
    '11. the active search is re-run in the new language, history kept',
    () async {
      final api = _Search();
      final c = ProviderContainer(
        overrides: [
          searchApiProvider.overrideWithValue(api),
          eventTrackerProvider.overrideWithValue(_NoTracker()),
        ],
      );
      addTearDown(c.dispose);
      c.listen(searchControllerProvider, (_, _) {});
      final controller = c.read(searchControllerProvider.notifier);

      await controller.searchProducts(rawQuery: 'case');
      expect(c.read(searchControllerProvider).results.single.name, 'r-ar');

      await switchTo(c, 'en');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = c.read(searchControllerProvider);
      expect(api.searched, <String>['case|ar', 'case|en']);
      expect(state.results.single.name, 'r-en');
      expect(state.query, 'case');
      expect(state.trendingSearches, <String>['trend-en']);
      expect(state.recentSearches, contains('case'), reason: 'history kept');

      // Rebuilding an existing notifier must not throw LateInitializationError.
      c.invalidate(searchControllerProvider);
      await c
          .read(searchControllerProvider.notifier)
          .searchProducts(rawQuery: 'again');
      expect(c.read(searchControllerProvider).results.single.name, 'r-en');
      // Let fire-and-forget history writes finish before the container goes.
      await Future<void>.delayed(const Duration(milliseconds: 100));
    },
  );

  test(
    '12. an old-language page request cannot publish into the new language',
    () async {
      final repo = _Products();
      final gate = repo.gates['ar'] = Completer<void>();
      final c = ProviderContainer(
        overrides: [productRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      const scope = 'category';
      c.listen(productsControllerProvider(scope), (_, _) {});
      final controller = c.read(productsControllerProvider(scope).notifier);

      final pending = controller.filterByCategory(7);
      await Future<void>.delayed(Duration.zero);
      expect(repo.asked, <String>['ar']);

      await switchTo(c, 'en');
      await c.read(productsControllerProvider(scope).future);
      gate.complete();
      await pending;
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final result = c.read(productsControllerProvider(scope)).value!;
      expect(result.products.single.name, 'p-en');
      // The scoped query (category) was kept, never an unscoped request.
      expect(repo.categories, everyElement(7));
    },
  );
}
