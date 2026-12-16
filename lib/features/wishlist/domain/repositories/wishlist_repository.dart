import '../../../product/domain/entities/product_entity.dart';

abstract class WishlistRepository {
  Future<List<int>> getWishlistIds();
  Future<List<ProductEntity>> getWishlist();
  Future<List<int>> toggleWishlist(int productId, {ProductEntity? product});

  /// Replaces saved snapshots by fresh ones (same ids, same order).
  Future<List<ProductEntity>> replaceSnapshots(Map<int, ProductEntity> fresh);

  Future<void> clearWishlist();
}
