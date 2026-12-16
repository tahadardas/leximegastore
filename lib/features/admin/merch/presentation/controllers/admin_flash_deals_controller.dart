import '../../../../../core/localization/content_language.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/cache/cache_policy.dart';
import '../../../../../core/cache/cache_store.dart';
import '../../../../home/presentation/controllers/home_sections_controller.dart';
import '../../../../product/presentation/controllers/product_details_controller.dart';
import '../../../../product/presentation/controllers/product_extras_controller.dart';
import '../../domain/entities/admin_merch_product.dart';
import '../../../../admin/merch/data/repositories/admin_merch_repository.dart';
import '../../../../product/presentation/controllers/paginated_products_controller.dart';

final adminFlashDealsControllerProvider =
    AsyncNotifierProvider<AdminFlashDealsController, List<AdminMerchProduct>>(
      AdminFlashDealsController.new,
    );

class AdminFlashDealsController extends AsyncNotifier<List<AdminMerchProduct>> {
  @override
  Future<List<AdminMerchProduct>> build() {
    return _fetch();
  }

  Future<List<AdminMerchProduct>> _fetch() async {
    return ref.read(adminMerchRepositoryProvider).getFlashDeals();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> scheduleDeal({
    required int productId,
    required double salePrice,
    required DateTime startsAt,
    required DateTime endsAt,
  }) async {
    state = const AsyncLoading();
    try {
      await ref
          .read(adminMerchRepositoryProvider)
          .scheduleFlashDeal(
            productId: productId,
            salePrice: salePrice,
            startsAt: startsAt,
            endsAt: endsAt,
          );
      await _invalidatePublicDeals(productId);
      state = await AsyncValue.guard(_fetch);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> cancelDeal(int productId) async {
    state = const AsyncLoading();
    try {
      await ref.read(adminMerchRepositoryProvider).deleteFlashDeal(productId);
      await _invalidatePublicDeals(productId);
      state = await AsyncValue.guard(_fetch);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> _invalidatePublicDeals(int productId) async {
    final cacheStore = ref.read(cacheStoreProvider);
    await Future.wait(<Future<void>>[
      for (final language in ContentLanguage.supported) ...[
        cacheStore.deleteByPrefix(
          CachePolicy.key(CacheKey.homeDeals, language: language),
        ),
        cacheStore.deleteByPrefix(
          CachePolicy.key(CacheKey.homeProducts, language: language),
        ),
        cacheStore.delete(
          CachePolicy.key(
            CacheKey.productDetails,
            language: language,
            suffix: 'id_$productId',
          ),
        ),
      ],
    ]);

    ref.invalidate(homeSectionsControllerProvider);
    ref.invalidate(
      paginatedProductsControllerProvider(const PaginatedProductsQuery.home()),
    );
    ref.invalidate(
      paginatedProductsControllerProvider(
        const PaginatedProductsQuery(sort: 'flash_deals'),
      ),
    );
    ref.invalidate(productDetailsControllerProvider('$productId'));
    ref.invalidate(productDetailsExtrasProvider(productId));
  }
}
