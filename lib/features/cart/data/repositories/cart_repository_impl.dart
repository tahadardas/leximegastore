import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_local_datasource.dart';
import '../datasources/cart_remote_datasource.dart';

/// Concrete implementation of [CartRepository] using local persistence.
class CartRepositoryImpl implements CartRepository {
  final CartLocalDatasource _localDatasource;
  final CartRemoteDatasource _remoteDatasource;

  CartRepositoryImpl({
    required CartLocalDatasource localDatasource,
    required CartRemoteDatasource remoteDatasource,
  }) : _localDatasource = localDatasource,
       _remoteDatasource = remoteDatasource;

  @override
  Future<List<CartItem>> getCart() => _localDatasource.getItems();

  @override
  Future<List<CartItem>> addItem(CartItem item) async {
    return _localDatasource.mutateItems((items) {
      final existingIndex = items.indexWhere((e) => e.cartKey == item.cartKey);
      if (existingIndex >= 0) {
        final existing = items[existingIndex];
        items[existingIndex] = existing.copyWith(qty: existing.qty + item.qty);
      } else {
        items.add(item);
      }
      return items;
    });
  }

  @override
  Future<List<CartItem>> removeItem(String cartKey) async {
    return _localDatasource.mutateItems((items) {
      items.removeWhere((e) => e.cartKey == cartKey);
      return items;
    });
  }

  @override
  Future<List<CartItem>> updateQty(String cartKey, int qty) async {
    return _localDatasource.mutateItems((items) {
      if (qty <= 0) {
        items.removeWhere((e) => e.cartKey == cartKey);
      } else {
        final index = items.indexWhere((e) => e.cartKey == cartKey);
        if (index >= 0) {
          items[index] = items[index].copyWith(qty: qty);
        }
      }
      return items;
    });
  }

  @override
  Future<List<CartItem>> clearCart() async {
    await _localDatasource.clear();
    return [];
  }

  @override
  Future<dynamic> validateCoupon(
    String code,
    double total,
    List<CartItem> items,
  ) {
    return _remoteDatasource.validateCoupon(code, total, items);
  }
}
