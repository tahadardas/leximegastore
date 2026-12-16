import '../../../../core/localization/content_language.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/services/home_product_ranking_service.dart';
import 'products_controller.dart';

@immutable
class PaginatedProductsQuery {
  final int perPage;
  final String? search;
  final int? categoryId;
  final int? brandId;
  final String? brandName;
  final String? sort;

  const PaginatedProductsQuery({
    this.perPage = 20,
    this.search,
    this.categoryId,
    this.brandId,
    this.brandName,
    this.sort,
  });

  const PaginatedProductsQuery.home()
    : this(
        perPage: 20,
        search: null,
        categoryId: null,
        brandId: null,
        brandName: null,
        sort: 'newest',
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedProductsQuery &&
          runtimeType == other.runtimeType &&
          perPage == other.perPage &&
          search == other.search &&
          categoryId == other.categoryId &&
          brandId == other.brandId &&
          brandName == other.brandName &&
          sort == other.sort;

  @override
  int get hashCode =>
      Object.hash(perPage, search, categoryId, brandId, brandName, sort);
}

@immutable
class PaginatedProductsState {
  final List<ProductEntity> items;
  final bool isLoadingInitial;
  final bool isLoadingNext;
  final bool hasMore;
  final Object? errorInitial;
  final Object? errorNext;
  final int currentPage;
  final int totalPages;
  final int perPage;
  final int totalItems;

  const PaginatedProductsState({
    required this.items,
    required this.isLoadingInitial,
    required this.isLoadingNext,
    required this.hasMore,
    required this.errorInitial,
    required this.errorNext,
    required this.currentPage,
    required this.totalPages,
    required this.perPage,
    required this.totalItems,
  });

  factory PaginatedProductsState.initial({required int perPage}) {
    return PaginatedProductsState(
      items: const <ProductEntity>[],
      isLoadingInitial: false,
      isLoadingNext: false,
      hasMore: true,
      errorInitial: null,
      errorNext: null,
      currentPage: 0,
      totalPages: 1,
      perPage: perPage,
      totalItems: 0,
    );
  }

  PaginatedProductsState copyWith({
    List<ProductEntity>? items,
    bool? isLoadingInitial,
    bool? isLoadingNext,
    bool? hasMore,
    int? currentPage,
    int? totalPages,
    int? perPage,
    int? totalItems,
    Object? Function()? errorInitial,
    Object? Function()? errorNext,
  }) {
    return PaginatedProductsState(
      items: items ?? this.items,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isLoadingNext: isLoadingNext ?? this.isLoadingNext,
      hasMore: hasMore ?? this.hasMore,
      errorInitial: errorInitial != null ? errorInitial() : this.errorInitial,
      errorNext: errorNext != null ? errorNext() : this.errorNext,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      perPage: perPage ?? this.perPage,
      totalItems: totalItems ?? this.totalItems,
    );
  }
}

final paginatedProductsControllerProvider =
    AutoDisposeNotifierProviderFamily<
      PaginatedProductsController,
      PaginatedProductsState,
      PaginatedProductsQuery
    >(PaginatedProductsController.new);

class PaginatedProductsController
    extends
        AutoDisposeFamilyNotifier<
          PaginatedProductsState,
          PaginatedProductsQuery
        > {
  final Map<int, List<ProductEntity>> _pages = <int, List<ProductEntity>>{};
  final HomeProductRankingService _homeRankingService =
      const HomeProductRankingService();
  static const HomeProductRankingOptions _homeRankingOptions =
      HomeProductRankingOptions(
        newestPinnedCount: 0,
        maxSameBrandConsecutive: 1,
        maxSameCategoryConsecutive: 1,
        randomJitter: 0.0,
      );
  static const int _homeInitialPrefetchPages = 2;
  static const int _homeInitialMinBrandBuckets = 2;
  static const int _homeDiversityFallbackPages = 1;
  static const String _homeDiversityFallbackSort = 'top_rated';
  int _homeRankingSeed = 0;
  int _activeRequestId = 0;

  ProductRepository get _repository => ref.read(productRepositoryProvider);

  @override
  PaginatedProductsState build(PaginatedProductsQuery arg) {
    ref.watch(contentLanguageProvider);
    // Every request started before this rebuild (initial, silent, next page,
    // prefetch, fallback) belongs to the previous language and must not
    // repopulate the state that build() just cleared.
    _activeRequestId++;
    final keepAliveLink = ref.keepAlive();
    final timer = Timer(const Duration(minutes: 5), keepAliveLink.close);
    ref.onDispose(timer.cancel);

    // Always schedule an initial load when build() is called, because
    // build() resets the state to empty.
    Future<void>.microtask(loadInitial);

    return PaginatedProductsState.initial(perPage: arg.perPage);
  }

  Future<void> loadInitial() async {
    if (state.isLoadingInitial) {
      return;
    }

    final requestId = ++_activeRequestId;
    if (_shouldApplyHomeRanking) {
      _homeRankingSeed = _nextRankingSeed();
    }

    _pages.clear();
    state = state.copyWith(
      isLoadingInitial: true,
      isLoadingNext: false,
      items: const <ProductEntity>[],
      hasMore: true,
      currentPage: 0,
      totalPages: 1,
      totalItems: 0,
      errorInitial: () => null,
      errorNext: () => null,
    );

    try {
      // Paint a valid cached first page immediately, then replace it with a
      // fresh network page in the background. This avoids making every page
      // opening wait for the WordPress bootstrap latency.
      final result = await _fetchPage(page: 1, preferCache: true);
      if (requestId != _activeRequestId) {
        return;
      }

      final uniqueItems = _dedupeProducts(result.products);
      _pages[1] = uniqueItems;

      // Paint the first network page immediately. Home-feed diversity
      // enrichment may require extra requests, but it must never block the
      // first useful frame or make a healthy API feel slow.
      state = state.copyWith(
        items: _applyHomeRankingIfNeeded(uniqueItems),
        currentPage: uniqueItems.isEmpty ? 0 : 1,
        totalPages: result.totalPages > 0 ? result.totalPages : 1,
        totalItems: result.total > 0 ? result.total : uniqueItems.length,
        hasMore: _resolveHasMore(
          result: result,
          page: 1,
          pageItemsCount: uniqueItems.length,
          loadedItemsCount: uniqueItems.length,
        ),
        errorInitial: () => null,
      );

      var mergedItems = uniqueItems;
      var lastResult = result;
      var lastPage = uniqueItems.isEmpty ? 0 : 1;
      var lastPageItemsCount = uniqueItems.length;

      // Home feed: prefetch a small initial pool so brand/category diversity
      // can be applied to "All products" from the first render.
      if (_shouldApplyHomeRanking &&
          uniqueItems.isNotEmpty &&
          _countDistinctBrandBuckets(mergedItems) <
              _homeInitialMinBrandBuckets) {
        final maxPrefetchPage = _resolveHomeInitialPrefetchMaxPage(
          totalPages: result.totalPages,
        );
        for (var page = 2; page <= maxPrefetchPage; page++) {
          final hasMoreBeforePrefetch = _resolveHasMore(
            result: lastResult,
            page: lastPage <= 0 ? 1 : lastPage,
            pageItemsCount: lastPageItemsCount,
            loadedItemsCount: mergedItems.length,
          );
          if (!hasMoreBeforePrefetch) {
            break;
          }

          try {
            final prefetched = await _fetchPage(page: page, preferCache: false);
            if (requestId != _activeRequestId) {
              return;
            }

            final prefetchedItems = _dedupeProducts(prefetched.products);
            _pages[page] = prefetchedItems;
            mergedItems = _mergeUniqueById(mergedItems, prefetchedItems);
            lastResult = prefetched;
            lastPage = page;
            lastPageItemsCount = prefetchedItems.length;

            if (_countDistinctBrandBuckets(mergedItems) >=
                _homeInitialMinBrandBuckets) {
              break;
            }
          } catch (_) {
            // Keep page 1 result if additional prefetch fails.
            break;
          }
        }
      }

      // If newest pages are dominated by one brand, enrich the pool with a
      // small top-rated sample only for ranking diversity.
      if (_shouldApplyHomeRanking &&
          mergedItems.isNotEmpty &&
          _countDistinctBrandBuckets(mergedItems) <
              _homeInitialMinBrandBuckets) {
        for (var page = 1; page <= _homeDiversityFallbackPages; page++) {
          try {
            final fallback = await _fetchHomeDiversityFallbackPage(page: page);
            if (requestId != _activeRequestId) {
              return;
            }

            final fallbackItems = _dedupeProducts(fallback.products);
            mergedItems = _mergeUniqueById(mergedItems, fallbackItems);
            if (_countDistinctBrandBuckets(mergedItems) >=
                _homeInitialMinBrandBuckets) {
              break;
            }
          } catch (_) {
            break;
          }
        }
      }

      final rankedItems = _applyHomeRankingIfNeeded(mergedItems);
      final resolvedCurrentPage = mergedItems.isEmpty
          ? 0
          : (lastPage <= 0 ? 1 : lastPage);
      final hasMore = _resolveHasMore(
        result: lastResult,
        page: resolvedCurrentPage <= 0 ? 1 : resolvedCurrentPage,
        pageItemsCount: lastPageItemsCount,
        loadedItemsCount: mergedItems.length,
      );

      state = state.copyWith(
        items: rankedItems,
        isLoadingInitial: false,
        currentPage: resolvedCurrentPage,
        totalPages: lastResult.totalPages > 0 ? lastResult.totalPages : 1,
        totalItems: lastResult.total > 0
            ? lastResult.total
            : mergedItems.length,
        hasMore: hasMore,
        errorInitial: () => null,
      );
      if (result.fromCache) {
        unawaited(refreshSilently(forceRefresh: true));
      }
    } catch (error) {
      if (requestId != _activeRequestId) {
        return;
      }

      state = state.copyWith(
        isLoadingInitial: false,
        hasMore: false,
        currentPage: 0,
        totalItems: 0,
        errorInitial: () => error,
      );
    }
  }

  Future<void> refresh() async {
    await loadInitial();
  }

  Future<void> refreshSilently({bool forceRefresh = false}) async {
    if (state.isLoadingInitial || state.isLoadingNext) {
      return;
    }

    final requestId = ++_activeRequestId;

    try {
      final result = await _fetchPage(page: 1, preferCache: !forceRefresh);
      if (requestId != _activeRequestId) {
        return;
      }

      final uniqueItems = _dedupeProducts(result.products);
      _pages
        ..clear()
        ..[1] = uniqueItems;

      final hasMore = _resolveHasMore(
        result: result,
        page: 1,
        pageItemsCount: uniqueItems.length,
        loadedItemsCount: uniqueItems.length,
      );

      state = state.copyWith(
        items: _applyHomeRankingIfNeeded(uniqueItems),
        currentPage: uniqueItems.isEmpty ? 0 : 1,
        totalPages: result.totalPages > 0 ? result.totalPages : 1,
        totalItems: result.total > 0 ? result.total : uniqueItems.length,
        hasMore: hasMore,
        errorInitial: () => null,
        errorNext: () => null,
      );
    } catch (_) {
      // Keep the currently visible products if a background refresh fails.
    }
  }

  Future<void> retryInitial() async {
    await loadInitial();
  }

  Future<void> loadNextPage() async {
    if (state.isLoadingInitial || state.isLoadingNext || !state.hasMore) {
      return;
    }

    final nextPage = state.currentPage + 1;
    if (nextPage <= 0) {
      return;
    }

    final cachedPage = _pages[nextPage];
    if (cachedPage != null) {
      _commitNextPageFromCache(nextPage, cachedPage);
      return;
    }

    final requestId = ++_activeRequestId;
    state = state.copyWith(isLoadingNext: true, errorNext: () => null);

    try {
      final result = await _fetchPage(page: nextPage, preferCache: false);
      if (requestId != _activeRequestId) {
        return;
      }

      final pageItems = _dedupeProducts(result.products);
      _pages[nextPage] = pageItems;

      final merged = _mergeUniqueById(state.items, pageItems);
      final rankedMerged = _applyHomeRankingIfNeeded(merged);
      final addedCount = merged.length - state.items.length;
      final hasMore = _resolveHasMore(
        result: result,
        page: nextPage,
        pageItemsCount: pageItems.length,
        loadedItemsCount: merged.length,
      );

      bool stopForcefully = false;
      if (addedCount == 0 && hasMore) {
        // If we added nothing but there is still "more" remotely,
        // we might be in a "pagination hole".
        // We we allow up to 3 skip attempts in the backend refill,
        // but here we just ensure we don't kill the hasMore flag.
      } else if (pageItems.isEmpty && !hasMore) {
        stopForcefully = true;
      }

      state = state.copyWith(
        items: rankedMerged,
        isLoadingNext: false,
        currentPage: nextPage,
        totalPages: result.totalPages > 0
            ? result.totalPages
            : state.totalPages,
        totalItems: result.total > 0
            ? result.total
            : (state.totalItems > 0 ? state.totalItems : merged.length),
        hasMore: stopForcefully ? false : hasMore,
        errorNext: () => null,
      );
    } catch (error) {
      if (requestId != _activeRequestId) {
        return;
      }

      state = state.copyWith(isLoadingNext: false, errorNext: () => error);
    }
  }

  Future<void> retryNext() async {
    state = state.copyWith(errorNext: () => null);
    await loadNextPage();
  }

  Future<ProductListResult> _fetchPage({
    required int page,
    required bool preferCache,
  }) {
    return _repository.fetchProducts(
      page: page,
      perPage: arg.perPage,
      search: (arg.search ?? '').trim().isEmpty ? null : arg.search,
      categoryId: arg.categoryId,
      brandId: arg.brandId,
      brandName: (arg.brandName ?? '').trim().isEmpty ? null : arg.brandName,
      sort: arg.sort,
      preferCache: preferCache,
    );
  }

  bool _resolveHasMore({
    required ProductListResult result,
    required int page,
    required int pageItemsCount,
    required int loadedItemsCount,
  }) {
    if (result.total > 0 && loadedItemsCount >= result.total) {
      return false;
    }

    if (result.totalPages > 0) {
      if (page >= result.totalPages) {
        return false;
      }
      return true;
    }

    if (result.hasMore) {
      return true;
    }

    return pageItemsCount >= state.perPage;
  }

  void _commitNextPageFromCache(int nextPage, List<ProductEntity> pageItems) {
    final merged = _mergeUniqueById(state.items, pageItems);
    final rankedMerged = _applyHomeRankingIfNeeded(merged);
    final addedCount = merged.length - state.items.length;
    final hasMore = state.totalItems > 0
        ? merged.length < state.totalItems
        : (state.totalPages <= 1 && state.hasMore)
        ? pageItems.length >= state.perPage
        : (state.totalPages > 0
              ? nextPage < state.totalPages
              : pageItems.length >= state.perPage);
    state = state.copyWith(
      items: rankedMerged,
      currentPage: nextPage,
      hasMore: addedCount > 0 ? hasMore : false,
      errorNext: () => null,
    );
  }

  List<ProductEntity> _dedupeProducts(List<ProductEntity> source) {
    final seen = <int>{};
    final deduped = <ProductEntity>[];
    for (final item in source) {
      if (seen.add(item.id)) {
        deduped.add(item);
      }
    }
    return deduped;
  }

  List<ProductEntity> _mergeUniqueById(
    List<ProductEntity> current,
    List<ProductEntity> incoming,
  ) {
    final map = <int, ProductEntity>{for (final item in current) item.id: item};
    for (final item in incoming) {
      map[item.id] = item;
    }
    return map.values.toList(growable: false);
  }

  List<ProductEntity> _applyHomeRankingIfNeeded(List<ProductEntity> items) {
    if (!_shouldApplyHomeRanking || items.length <= 1) {
      return items;
    }

    return _homeRankingService.rankProductsForHome(
      items,
      options: _homeRankingOptions,
      randomSeed: _homeRankingSeed,
    );
  }

  bool get _shouldApplyHomeRanking {
    final search = (arg.search ?? '').trim();
    final brandName = (arg.brandName ?? '').trim();
    final sort = (arg.sort ?? '').trim().toLowerCase();

    return search.isEmpty &&
        arg.categoryId == null &&
        arg.brandId == null &&
        brandName.isEmpty &&
        sort == 'newest';
  }

  int _nextRankingSeed() {
    final now = DateTime.now().toUtc();
    return now.year * 10000 + now.month * 100 + now.day;
  }

  int _resolveHomeInitialPrefetchMaxPage({required int totalPages}) {
    if (totalPages > 0) {
      return totalPages < _homeInitialPrefetchPages
          ? totalPages
          : _homeInitialPrefetchPages;
    }
    return _homeInitialPrefetchPages;
  }

  Future<ProductListResult> _fetchHomeDiversityFallbackPage({
    required int page,
  }) {
    return _repository.fetchProducts(
      page: page,
      perPage: arg.perPage,
      search: null,
      categoryId: null,
      brandId: null,
      brandName: null,
      sort: _homeDiversityFallbackSort,
      preferCache: false,
    );
  }

  int _countDistinctBrandBuckets(List<ProductEntity> items) {
    final buckets = <String>{};
    for (final item in items) {
      buckets.add(_brandBucketKey(item));
      if (buckets.length >= _homeInitialMinBrandBuckets) {
        return buckets.length;
      }
    }
    return buckets.length;
  }

  String _brandBucketKey(ProductEntity item) {
    if (item.brandId != null && item.brandId! > 0) {
      return 'id:${item.brandId}';
    }

    final normalized = item.brandName.trim().toLowerCase();
    if (normalized.isNotEmpty) {
      return 'name:$normalized';
    }

    // Unknown brand should not collapse all unknown products into one bucket.
    return 'unknown:${item.id}';
  }
}
