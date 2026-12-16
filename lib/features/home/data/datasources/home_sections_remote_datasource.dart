import '../../../../l10n/l10n_global.dart';
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/constants/endpoints.dart';
import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/cache_store.dart';
import '../../../../core/localization/content_language.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/safe_parsers.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../product/data/models/product_model.dart';
import '../../../product/domain/entities/product_entity.dart';
import '../../../product/domain/entities/product_mapper.dart';
import '../models/home_ad_banner_model.dart';
import '../models/home_discovery_tab_model.dart';
import '../models/home_section_model.dart';

final homeSectionsRemoteDatasourceProvider =
    Provider<HomeSectionsRemoteDatasource>((ref) {
      return HomeSectionsRemoteDatasource(
        ref.watch(dioClientProvider),
        cacheStore: ref.watch(cacheStoreProvider),
      );
    });

class HomeSectionsRemoteDatasource {
  final DioClient _client;
  final CacheStore _cacheStore;
  final Connectivity _connectivity = Connectivity();
  static const Duration _timeSensitiveHomeCacheTtl = Duration(seconds: 45);

  HomeSectionsRemoteDatasource(this._client, {required CacheStore cacheStore})
    : _cacheStore = cacheStore;

  /// Background refreshes in flight, so one language/key never refreshes twice.
  final Map<String, Future<void>> _refreshing = <String, Future<void>>{};

  Future<void> _dedupedRefresh(String key, Future<void> Function() run) {
    return _refreshing.putIfAbsent(
      key,
      () => run().whenComplete(() => _refreshing.remove(key)),
    );
  }

  Future<void> clearHomeCache() async {
    await _cacheStore.deleteAll([
      ...CachePolicy.keysForAllLanguages(CacheKey.homeProducts),
      ...CachePolicy.keysForAllLanguages(CacheKey.homeDeals),
      ...CachePolicy.keysForAllLanguages(CacheKey.homeCategories),
      ...CachePolicy.keysForAllLanguages(CacheKey.homeAdBanners),
      ...CachePolicy.keysForAllLanguages(CacheKey.categoriesStrip),
      ...CachePolicy.keysForAllLanguages(
        CacheKey.categoriesList,
        suffix: 'strip_payload',
      ),
    ]);
  }

  Future<List<HomeSectionModel>> getSections({
    bool preferCache = true,
    ContentRequestContext? context,
  }) async {
    // One language for the whole operation: read, fetch, write, refresh.
    final ctx = context ?? ContentLanguage.capture();
    final cacheKey = CachePolicy.key(
      CacheKey.homeProducts,
      language: ctx.languageCode,
    );
    final cached = preferCache ? await _cacheStore.readJson(cacheKey) : null;

    // Rendering cached content must not wait for connectivity or a remote
    // version probe. The production WordPress bootstrap currently adds about
    // one second to even the tiny version endpoint.
    if (preferCache && cached != null && _canServeCachedSections(cached)) {
      unawaited(_refreshHomeCacheSilently(ctx));
      return _parseSections(cached.data['payload']);
    }

    final hasConnection = await _hasConnection();

    // 1) Fast path for offline mode: serve cache if available.
    if (!hasConnection) {
      if (cached != null) {
        return _parseSections(cached.data['payload']);
      }
      // IMPORTANT: Do not hard-fail to empty here.
      // Some Android devices report transient "none" on connectivity checks
      // while network is actually available. We still try one network fetch.
    }

    try {
      final payload = await _fetchSectionsPayload(ctx);
      await _saveHomePayload(payload, ctx);
      final sections = _parseSections(payload);

      if (sections.isNotEmpty) {
        return sections;
      }

      final fallbackProducts = await _getFallbackProducts(ctx);
      if (fallbackProducts.isNotEmpty) {
        return [
          HomeSectionModel(
            id: 0,
            titleAr: appL10n.allProducts,
            type: 'fallback_all_products',
            sortOrder: 0,
            termId: null,
            items: fallbackProducts,
          ),
        ];
      }

      return const [];
    } catch (error) {
      // 3. Network Fetch Failed: Fallback to cache even if preferCache was false
      final fallbackCache = await _cacheStore.readJson(cacheKey);
      if (fallbackCache != null) {
        return _parseSections(fallbackCache.data['payload']);
      }

      // 4) Final graceful fallback: try generic products feed so the home page
      // can still render content instead of failing hard.
      final fallbackProducts = _shouldUseProductFeedFallback(error)
          ? await _getFallbackProducts(ctx)
          : const <ProductEntity>[];
      if (fallbackProducts.isNotEmpty) {
        return [
          HomeSectionModel(
            id: 0,
            titleAr: appL10n.allProducts,
            type: 'fallback_all_products',
            sortOrder: 0,
            termId: null,
            items: fallbackProducts,
          ),
        ];
      }

      return const [];
    }
  }

  Future<List<HomeAdBannerModel>> getAdBanners({
    bool preferCache = true,
    ContentRequestContext? context,
  }) async {
    final ctx = context ?? ContentLanguage.capture();
    final cacheKey = CachePolicy.key(
      CacheKey.homeAdBanners,
      language: ctx.languageCode,
    );
    final cached = preferCache ? await _cacheStore.readJson(cacheKey) : null;

    if (preferCache && cached != null) {
      unawaited(_refreshAdBannersCacheSilently(ctx));
      return _parseAdBanners(cached.data['payload']);
    }

    try {
      final payload = await _fetchAdBannersPayload(ctx);
      await _saveAdBannersPayload(payload, ctx);
      return _parseAdBanners(payload);
    } catch (_) {
      if (cached != null) {
        return _parseAdBanners(cached.data['payload']);
      }
      return const [];
    }
  }

  Future<dynamic> _fetchSectionsPayload(ContentRequestContext ctx) async {
    final response = await _client.get(
      Endpoints.homeSections(),
      options: Options(extra: const {'requiresAuth': false}),
      contentContext: ctx,
    );
    return response.data;
  }

  Future<dynamic> _fetchAdBannersPayload(ContentRequestContext ctx) async {
    final response = await _client.get(
      Endpoints.homeAdBanners(),
      options: Options(extra: const {'requiresAuth': false}),
      contentContext: ctx,
    );
    return response.data;
  }

  Future<void> _refreshHomeCacheSilently(ContentRequestContext ctx) {
    return _dedupedRefresh('sections:${ctx.languageCode}', () async {
      final hasConnection = await _hasConnection();
      if (!hasConnection) {
        return;
      }

      try {
        final payload = await _fetchSectionsPayload(ctx);
        await _saveHomePayload(payload, ctx);
      } catch (_) {
        // Keep stale cache when background refresh fails.
      }
    });
  }

  Future<void> _refreshAdBannersCacheSilently(ContentRequestContext ctx) {
    return _dedupedRefresh('banners:${ctx.languageCode}', () async {
      final hasConnection = await _hasConnection();
      if (!hasConnection) {
        return;
      }

      try {
        final payload = await _fetchAdBannersPayload(ctx);
        await _saveAdBannersPayload(payload, ctx);
      } catch (_) {
        // Keep stale banner cache when background refresh fails.
      }
    });
  }

  /// Saved under the language the request was made in, never the language
  /// selected by the time the response arrives.
  Future<void> _saveHomePayload(
    dynamic payload,
    ContentRequestContext ctx,
  ) async {
    final now = DateTime.now();
    final version = _extractPayloadVersion(payload);

    await _cacheStore.saveJsonWithMeta(
      CachePolicy.key(CacheKey.homeProducts, language: ctx.languageCode),
      {'payload': payload},
      savedAt: now,
      version: version > 0 ? version.toString() : '',
      locale: ctx.languageCode,
    );

    final products = _extractProductRows(payload);
    await _cacheStore.saveJsonWithMeta(
      CachePolicy.key(CacheKey.homeDeals, language: ctx.languageCode),
      {'payload': _extractDeals(products)},
      savedAt: now,
      version: version > 0 ? version.toString() : '',
      locale: ctx.languageCode,
    );
  }

  Future<void> _saveAdBannersPayload(
    dynamic payload,
    ContentRequestContext ctx,
  ) async {
    await _cacheStore.saveJsonWithMeta(
      CachePolicy.key(CacheKey.homeAdBanners, language: ctx.languageCode),
      {'payload': payload},
      savedAt: DateTime.now(),
      locale: ctx.languageCode,
    );
  }

  List<HomeSectionModel> _parseSections(dynamic payload) {
    final rows = extractList(payload);
    final sections = <HomeSectionModel>[];

    for (final row in rows) {
      if (row is! Map) {
        continue;
      }

      final map = Map<String, dynamic>.from(row);
      final products = _extractProductsFromSection(map);

      final tabRows = extractList(map['tabs']);
      final tabs = <HomeDiscoveryTabModel>[];
      for (final tabRow in tabRows) {
        if (tabRow is Map) {
          final tabMap = Map<String, dynamic>.from(tabRow);
          final tabProducts = _extractProductsFromSection(tabMap);
          final tab = HomeDiscoveryTabModel.fromJson(tabMap, tabProducts);
          if (tab.isActive) {
            tabs.add(tab);
          }
        }
      }
      tabs.sort((a, b) {
        final order = a.sortOrder.compareTo(b.sortOrder);
        if (order != 0) {
          return order;
        }
        return a.id.compareTo(b.id);
      });

      sections.add(
        HomeSectionModel(
          id: parseInt(map['id']),
          titleAr: TextNormalizer.normalize(map['title_ar']),
          type: (map['type'] ?? 'manual_products').toString(),
          sortOrder: parseInt(map['sort_order']),
          termId: map['term_id'] == null ? null : parseInt(map['term_id']),
          isActive: map['is_active'] != false,
          subtitleAr: TextNormalizer.normalize(map['subtitle_ar']),
          layout: (map['layout'] ?? '').toString(),
          showViewAll: parseBool(map['show_view_all']),
          viewAllUrl: (map['view_all_url'] ?? '').toString(),
          icon: (map['icon'] ?? '').toString(),
          backgroundColor: (map['background_color'] ?? '').toString(),
          accentColor: (map['accent_color'] ?? '').toString(),
          items: products,
          tabs: tabs,
        ),
      );
    }

    if (sections.isNotEmpty) {
      return sections;
    }

    final products = _extractProductsFromSection({
      'items': _extractProductRows(payload),
    });
    if (products.isEmpty) {
      return const [];
    }

    return [
      HomeSectionModel(
        id: 0,
        titleAr: appL10n.allProducts,
        type: 'fallback_all_products',
        sortOrder: 0,
        termId: null,
        items: products,
      ),
    ];
  }

  List<HomeAdBannerModel> _parseAdBanners(dynamic payload) {
    final rows = extractList(payload);
    return rows
        .whereType<Map>()
        .map(
          (row) => HomeAdBannerModel.fromJson(Map<String, dynamic>.from(row)),
        )
        .where((item) => item.imageUrl.trim().isNotEmpty)
        .toList(growable: false);
  }

  List<ProductEntity> _extractProductsFromSection(
    Map<String, dynamic> section,
  ) {
    final itemsRaw = extractList(section['items']);
    final items = <ProductEntity>[];
    final type = (section['type'] ?? '').toString().trim().toLowerCase();
    final isTimeSensitiveSection = type == 'flash_deals' || type == 'on_sale';

    for (final item in itemsRaw) {
      if (item is! Map<String, dynamic>) {
        continue;
      }
      final product = ProductModel.fromJson(item).toEntity();
      if (isTimeSensitiveSection && !product.isSaleActive) {
        continue;
      }
      items.add(product);
    }

    return items;
  }

  List<Map<String, dynamic>> _extractProductRows(dynamic payload) {
    final rows = extractList(payload);
    final products = <Map<String, dynamic>>[];

    for (final row in rows) {
      if (row is! Map) {
        continue;
      }
      final section = Map<String, dynamic>.from(row);
      final items = extractList(section['items']);
      for (final item in items) {
        if (item is Map<String, dynamic>) {
          products.add(item);
        }
      }
    }

    return products;
  }

  List<Map<String, dynamic>> _extractDeals(
    List<Map<String, dynamic>> products,
  ) {
    final deals = <Map<String, dynamic>>[];

    for (final item in products) {
      final product = ProductModel.fromJson(item).toEntity();
      if (product.isSaleActive) {
        deals.add(item);
      }
      if (deals.length >= 24) {
        break;
      }
    }

    return deals;
  }

  Future<List<dynamic>> _rawFallbackRows(ContentRequestContext ctx) async {
    final response = await _client.get(
      Endpoints.productsPath,
      queryParameters: const {'page': 1, 'per_page': 20, 'sort': 'newest'},
      options: Options(extra: const {'requiresAuth': false}),
      contentContext: ctx,
    );
    return extractList(response.data);
  }

  Future<List<ProductEntity>> _getFallbackProducts(
    ContentRequestContext ctx,
  ) async {
    try {
      final rows = await _rawFallbackRows(ctx);
      final products = <ProductEntity>[];
      for (final row in rows) {
        if (row is! Map<String, dynamic>) {
          continue;
        }
        products.add(ProductModel.fromJson(row).toEntity());
      }
      return products;
    } catch (_) {
      return const [];
    }
  }

  bool _shouldUseProductFeedFallback(Object error) {
    if (error is! DioException) {
      return false;
    }

    final status = error.response?.statusCode ?? 0;
    if (status >= 500 && status < 600) {
      return true;
    }

    return status == 404 || status == 405;
  }

  bool _canServeCachedSections(CachedJsonEntry cached) {
    final payload = cached.data['payload'];
    final ttl = _containsTimeSensitiveContent(payload)
        ? _timeSensitiveHomeCacheTtl
        : CachePolicy.ttl(CacheKey.homeProducts);
    return DateTime.now().difference(cached.savedAt) <= ttl;
  }

  bool _containsTimeSensitiveContent(dynamic payload) {
    final rows = extractList(payload);
    for (final row in rows) {
      if (row is! Map) {
        continue;
      }
      final type = (row['type'] ?? '').toString().trim().toLowerCase();
      if (type == 'flash_deals' || type == 'on_sale') {
        return true;
      }

      for (final item in extractList(row['items'])) {
        if (item is Map &&
            parseDouble(item['sale_price']) > 0 &&
            parseDouble(item['regular_price']) >
                parseDouble(item['sale_price'])) {
          return true;
        }
      }

      for (final tab in extractList(row['tabs'])) {
        if (tab is! Map) {
          continue;
        }
        for (final item in extractList(tab['items'])) {
          if (item is Map &&
              parseDouble(item['sale_price']) > 0 &&
              parseDouble(item['regular_price']) >
                  parseDouble(item['sale_price'])) {
            return true;
          }
        }
      }
    }
    return false;
  }

  int _extractPayloadVersion(dynamic payload) {
    if (payload is! Map) {
      return 0;
    }

    final root = Map<String, dynamic>.from(payload);
    final rootVersion = int.tryParse(root['version']?.toString() ?? '') ?? 0;
    if (rootVersion > 0) {
      return rootVersion;
    }

    final data = root['data'];
    if (data is Map) {
      return int.tryParse(data['version']?.toString() ?? '') ?? 0;
    }

    return 0;
  }

  Future<bool> _hasConnection() async {
    try {
      final results = await _connectivity.checkConnectivity();
      if (results.isEmpty) {
        return false;
      }
      return results.any((item) => item != ConnectivityResult.none);
    } catch (_) {
      // Fail-open: if connectivity plugin throws unexpectedly,
      // allow network request attempt instead of hard-offline state.
      return true;
    }
  }
}
