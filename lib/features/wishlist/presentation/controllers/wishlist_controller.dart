import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lexi_mega_store/core/localization/content_language.dart';
import 'package:lexi_mega_store/features/product/presentation/controllers/products_controller.dart';
import 'package:lexi_mega_store/features/product/domain/entities/product_entity.dart';
import 'package:lexi_mega_store/features/wishlist/data/datasources/wishlist_local_datasource.dart';
import 'package:lexi_mega_store/features/wishlist/data/repositories/wishlist_repository_impl.dart';
import 'package:lexi_mega_store/features/wishlist/domain/repositories/wishlist_repository.dart';

final wishlistLocalDatasourceProvider = Provider<WishlistLocalDatasource>((
  ref,
) {
  return WishlistLocalDatasource();
});

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return WishlistRepositoryImpl(
    localDatasource: ref.watch(wishlistLocalDatasourceProvider),
  );
});

final _wishlistIdsStateProvider = StateProvider<Set<int>>((_) => <int>{});

final wishlistControllerProvider =
    AsyncNotifierProvider<WishlistController, List<ProductEntity>>(
      WishlistController.new,
    );

class WishlistController extends AsyncNotifier<List<ProductEntity>> {
  @override
  Future<List<ProductEntity>> build() async {
    // The saved products follow the app language; the list itself is never
    // cleared or reordered by a language change.
    ref.listen<String>(contentLanguageProvider, (previous, next) {
      if (previous != null && previous != next) {
        unawaited(refreshLocalizedDisplay());
      }
    });
    return _loadLocalWishlist();
  }

  Future<void> refreshLocalizedDisplay() async {
    final ctx = ContentLanguage.capture();
    final products = state.valueOrNull ?? const <ProductEntity>[];
    if (products.isEmpty) return;

    final fresh = <int, ProductEntity>{};
    for (final product in products) {
      try {
        final updated = await ref
            .read(productRepositoryProvider)
            .getProductById('${product.id}');
        if (updated.id == product.id) fresh[product.id] = updated;
      } catch (_) {
        // Keep the saved snapshot.
      }
    }
    if (!ctx.isCurrent || fresh.isEmpty) return;

    final next = await ref
        .read(wishlistRepositoryProvider)
        .replaceSnapshots(fresh);
    state = AsyncData(next);
  }

  Future<List<ProductEntity>> _loadLocalWishlist() async {
    final repository = ref.read(wishlistRepositoryProvider);
    final products = await repository.getWishlist();
    _setIds(products.map((e) => e.id).toSet());
    return products;
  }

  void _setIds(Set<int> ids) {
    ref.read(_wishlistIdsStateProvider.notifier).state = ids;
  }

  Future<void> toggle(int productId, {ProductEntity? product}) async {
    final repository = ref.read(wishlistRepositoryProvider);
    final previous = state;

    try {
      final ids = await repository.toggleWishlist(productId, product: product);
      _setIds(ids.toSet());
      state = await AsyncValue.guard(() => repository.getWishlist());
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<void> remove(int productId) async {
    await toggle(productId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_loadLocalWishlist);
  }

  Future<void> clear() async {
    await ref.read(wishlistRepositoryProvider).clearWishlist();
    _setIds({});
    state = const AsyncData([]);
  }
}

// Provider for quick lookup of wishlist IDs (e.g. for heart icons)
final wishlistIdsProvider = Provider<Set<int>>((ref) {
  final ids = ref.watch(_wishlistIdsStateProvider);
  if (ids.isNotEmpty) {
    return ids;
  }
  final state = ref.watch(wishlistControllerProvider);
  return state.valueOrNull?.map((e) => e.id).toSet() ?? const <int>{};
});
