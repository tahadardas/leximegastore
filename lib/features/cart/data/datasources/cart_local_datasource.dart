import 'package:shared_preferences/shared_preferences.dart';
import 'package:synchronized/synchronized.dart';

import '../../domain/entities/cart_item.dart';

/// Local datasource for cart persistence via shared_preferences.
///
/// Maintains an in-memory cache for fast reads, with writes persisted
/// to shared_preferences as a JSON string.
class CartLocalDatasource {
  static const _storageKey = 'lexi_cart_items';

  /// In-memory cache ??" populated once on first [getItems] call.
  List<CartItem>? _cache;
  final Lock _mutationLock = Lock();

  /// Load cart items from disk (or cache).
  Future<List<CartItem>> getItems() async {
    return _mutationLock.synchronized(_readItemsUnlocked);
  }

  Future<List<CartItem>> _readItemsUnlocked() async {
    if (_cache != null) return List.of(_cache!);

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      _cache = [];
      return [];
    }

    _cache = CartItem.decodeList(raw);
    return List.of(_cache!);
  }

  /// Persist the current items list to disk and update cache.
  Future<void> saveItems(List<CartItem> items) async {
    await _mutationLock.synchronized(() => _saveItemsUnlocked(items));
  }

  Future<void> _saveItemsUnlocked(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, CartItem.encodeList(items));
    _cache = List.of(items);
  }

  /// Applies a read-modify-write operation atomically within this datasource.
  Future<List<CartItem>> mutateItems(
    List<CartItem> Function(List<CartItem> items) mutation,
  ) {
    return _mutationLock.synchronized(() async {
      final current = await _readItemsUnlocked();
      final updated = mutation(List<CartItem>.of(current));
      await _saveItemsUnlocked(updated);
      return List<CartItem>.of(updated);
    });
  }

  /// Replaces only what the customer reads (name and variation label) for
  /// the given cart keys. Identity, quantity, price, discounts and every
  /// other field are left exactly as they are.
  Future<List<CartItem>> applyDisplayUpdates(
    Map<String, ({String? name, String? variationLabel})> updates,
  ) {
    return mutateItems((items) {
      return [
        for (final item in items)
          if (updates[item.cartKey] case final update?)
            item.copyWith(
              name: (update.name ?? '').trim().isEmpty ? null : update.name,
              variationLabel: (update.variationLabel ?? '').trim().isEmpty
                  ? null
                  : update.variationLabel,
            )
          else
            item,
      ];
    });
  }

  /// Clear all cart data from disk and cache.
  Future<void> clear() async {
    await _mutationLock.synchronized(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      _cache = [];
    });
  }
}
