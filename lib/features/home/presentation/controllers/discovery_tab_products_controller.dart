import '../../../../core/localization/content_language.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../config/constants/endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../product/domain/entities/product_entity.dart';
import '../../../product/domain/entities/product_mapper.dart';
import '../../../product/data/models/product_model.dart';
import '../../../product/presentation/controllers/paginated_products_controller.dart'; // For PaginatedProductsState

final discoveryTabProductsControllerProvider =
    AutoDisposeNotifierProviderFamily<
      DiscoveryTabProductsController,
      PaginatedProductsState,
      DiscoveryTabProductsQuery
    >(DiscoveryTabProductsController.new);

class DiscoveryTabProductsController
    extends
        AutoDisposeFamilyNotifier<
          PaginatedProductsState,
          DiscoveryTabProductsQuery
        > {
  int _activeRequestId = 0;

  @override
  PaginatedProductsState build(DiscoveryTabProductsQuery arg) {
    ref.watch(contentLanguageProvider);
    // Schedule initial load on first build
    Future<void>.microtask(loadInitial);
    return PaginatedProductsState.initial(perPage: 20);
  }

  Future<void> loadInitial({bool forceRefresh = false}) async {
    if (state.isLoadingInitial) return;

    final requestId = ++_activeRequestId;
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
      final result = await _fetchPage(page: 1, forceRefresh: forceRefresh);
      if (requestId != _activeRequestId) return;

      state = state.copyWith(
        isLoadingInitial: false,
        items: result.items,
        currentPage: result.page,
        totalPages: result.totalPages,
        totalItems: result.totalItems,
        hasMore: result.page < result.totalPages,
      );
    } catch (e) {
      if (requestId != _activeRequestId) return;
      state = state.copyWith(isLoadingInitial: false, errorInitial: () => e);
    }
  }

  Future<void> loadNext() async {
    if (state.isLoadingNext || state.isLoadingInitial || !state.hasMore) {
      return;
    }

    final requestId = _activeRequestId;
    state = state.copyWith(isLoadingNext: true, errorNext: () => null);

    final nextPage = state.currentPage + 1;
    try {
      final result = await _fetchPage(page: nextPage);
      if (requestId != _activeRequestId) return;

      final updatedItems = [...state.items, ...result.items];
      state = state.copyWith(
        isLoadingNext: false,
        items: updatedItems,
        currentPage: result.page,
        totalPages: result.totalPages,
        totalItems: result.totalItems,
        hasMore: result.page < result.totalPages,
      );
    } catch (e) {
      if (requestId != _activeRequestId) return;
      state = state.copyWith(isLoadingNext: false, errorNext: () => e);
    }
  }

  Future<_DiscoveryTabResponse> _fetchPage({
    required int page,
    bool forceRefresh = false,
  }) async {
    final client = ref.read(dioClientProvider);
    final query = arg;
    final tabKey = query.key.trim();

    late final Response<dynamic> response;
    try {
      response = await client.get(
        tabKey.isNotEmpty
            ? Endpoints.discoveryTabProductsByKey(tabKey)
            : Endpoints.discoveryTabProducts(query.tabId),
        queryParameters: {
          'page': page,
          'per_page': state.perPage,
          if (forceRefresh) 'nocache': 1,
        },
        options: Options(extra: const {'requiresAuth': false}),
      );
    } on DioException catch (e) {
      if (tabKey.isNotEmpty && e.response?.statusCode == 404) {
        return _DiscoveryTabResponse.empty(page: page);
      }
      rethrow;
    }

    final data = response.data;
    if (data == null) {
      throw const FormatException('Empty response');
    }

    final rawItems = extractList(data);
    final items = <ProductEntity>[];
    for (final raw in rawItems) {
      if (raw is Map<String, dynamic>) {
        items.add(ProductModel.fromJson(raw).toEntity());
      } else if (raw is Map) {
        items.add(
          ProductModel.fromJson(Map<String, dynamic>.from(raw)).toEntity(),
        );
      }
    }

    // Parse pagination metadata
    int total = items.length;
    int totalPages = 1;
    int currentPage = page;

    final payload = extractMap(data);
    if (payload.isNotEmpty) {
      final pag = payload['pagination'];
      if (pag is Map) {
        currentPage = int.tryParse(pag['page']?.toString() ?? '') ?? page;
        total = int.tryParse(pag['total']?.toString() ?? '') ?? items.length;
        totalPages = int.tryParse(pag['total_pages']?.toString() ?? '') ?? 1;
      }
    }

    return _DiscoveryTabResponse(
      items: items,
      page: currentPage,
      totalPages: totalPages,
      totalItems: total,
    );
  }
}

class DiscoveryTabProductsQuery {
  final int tabId;
  final String key;

  const DiscoveryTabProductsQuery({required this.tabId, this.key = ''});

  @override
  bool operator ==(Object other) {
    return other is DiscoveryTabProductsQuery &&
        other.tabId == tabId &&
        other.key == key;
  }

  @override
  int get hashCode => Object.hash(tabId, key);
}

class _DiscoveryTabResponse {
  final List<ProductEntity> items;
  final int page;
  final int totalPages;
  final int totalItems;

  const _DiscoveryTabResponse({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  const _DiscoveryTabResponse.empty({required this.page})
    : items = const <ProductEntity>[],
      totalPages = 1,
      totalItems = 0;
}
