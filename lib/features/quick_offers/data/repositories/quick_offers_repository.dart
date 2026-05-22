import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../../../../core/cache/cache_store.dart';
import '../datasources/quick_offers_remote_datasource.dart';
import '../models/quick_offer_model.dart';

final quickOffersRepositoryProvider = Provider<QuickOffersRepository>((ref) {
  return QuickOffersRepository(
    ref.watch(quickOffersRemoteDatasourceProvider),
    ref.watch(cacheStoreProvider),
  );
});

class QuickOffersCacheEntry {
  final List<QuickOfferModel> offers;
  final DateTime fetchedAt;
  final String version;

  const QuickOffersCacheEntry({
    required this.offers,
    required this.fetchedAt,
    required this.version,
  });
}

class QuickOffersRepository {
  final QuickOffersRemoteDatasource _remote;
  final CacheStore _cacheStore;
  final Logger _logger = Logger();
  static const Duration _ttl = Duration(seconds: 60);

  QuickOffersRepository(this._remote, this._cacheStore);

  static const _activeCacheKey = 'quick_offers_active';
  static const _adminCacheKey = 'quick_offers_admin';

  Future<List<QuickOfferModel>> getActiveQuickOffers({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = await _readCache(_activeCacheKey);
      if (cached != null) {
        final now = DateTime.now();
        if (now.difference(cached.fetchedAt) <= _ttl) {
          _logger.d('[QuickOffers] Serving active offers from cache');
          return cached.offers;
        }
        final latestVersion = await _fetchVersion();
        if (cached.version == latestVersion) {
          _logger.d('[QuickOffers] Cache version matches, serving cached');
          return cached.offers;
        }
      }
    }

    try {
      final offers = await _remote.fetchActiveQuickOffers();
      final version = DateTime.now().millisecondsSinceEpoch.toString();
      await _saveCache(_activeCacheKey, offers, version);
      _logger.d('[QuickOffers] Fetched ${offers.length} active offers from server');
      return offers;
    } catch (e) {
      _logger.e('[QuickOffers] Server fetch failed: $e');
      final cached = await _readCache(_activeCacheKey);
      if (cached != null) {
        _logger.d('[QuickOffers] Falling back to stale cache (source=cache)');
        return cached.offers;
      }
      rethrow;
    }
  }

  Future<List<QuickOfferModel>> getAdminQuickOffers({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = await _readCache(_adminCacheKey);
      if (cached != null && DateTime.now().difference(cached.fetchedAt) <= _ttl) {
        _logger.d('[QuickOffers] Serving admin offers from cache');
        return cached.offers;
      }
    }

    try {
      final offers = await _remote.fetchAdminQuickOffers();
      await _saveCache(_adminCacheKey, offers, '');
      _logger.d('[QuickOffers] Fetched ${offers.length} admin offers from server');
      return offers;
    } catch (e) {
      _logger.e('[QuickOffers] Admin fetch failed: $e');
      final cached = await _readCache(_adminCacheKey);
      if (cached != null) return cached.offers;
      rethrow;
    }
  }

  Future<QuickOfferModel> createQuickOffer({
    required int productId,
    required String productName,
    required String productSku,
    required String imageUrl,
    required double regularPrice,
    required double salePrice,
    required String discountType,
    required double discountValue,
    required DateTime startsAt,
    required DateTime endsAt,
    int priority = 0,
    String stockScope = 'all',
    int? maxQuantityPerUser,
  }) async {
    final offer = await _remote.createQuickOffer(
      productId: productId,
      productName: productName,
      productSku: productSku,
      imageUrl: imageUrl,
      regularPrice: regularPrice,
      salePrice: salePrice,
      discountType: discountType,
      discountValue: discountValue,
      startsAt: startsAt,
      endsAt: endsAt,
      priority: priority,
      stockScope: stockScope,
      maxQuantityPerUser: maxQuantityPerUser,
    );

    await invalidateCache();
    _logger.d('[QuickOffers] Created offer #${offer.id} for product $productId');
    return offer;
  }

  Future<QuickOfferModel> updateQuickOffer(
    int id, {
    double? regularPrice,
    double? salePrice,
    String? discountType,
    double? discountValue,
    DateTime? startsAt,
    DateTime? endsAt,
    int? priority,
    String? stockScope,
    int? maxQuantityPerUser,
  }) async {
    final offer = await _remote.updateQuickOffer(
      id,
      regularPrice: regularPrice,
      salePrice: salePrice,
      discountType: discountType,
      discountValue: discountValue,
      startsAt: startsAt,
      endsAt: endsAt,
      priority: priority,
      stockScope: stockScope,
      maxQuantityPerUser: maxQuantityPerUser,
    );

    await invalidateCache();
    _logger.d('[QuickOffers] Updated offer #$id');
    return offer;
  }

  Future<void> deleteQuickOffer(int id) async {
    await _remote.deleteQuickOffer(id);
    await invalidateCache();
    _logger.d('[QuickOffers] Deleted offer #$id');
  }

  Future<void> activateQuickOffer(int id) async {
    await _remote.activateQuickOffer(id);
    await invalidateCache();
    _logger.d('[QuickOffers] Activated offer #$id');
  }

  Future<void> cancelQuickOffer(int id) async {
    await _remote.cancelQuickOffer(id);
    await invalidateCache();
    _logger.d('[QuickOffers] Cancelled offer #$id');
  }

  Future<void> invalidateCache() async {
    await _cacheStore.delete(_activeCacheKey);
    await _cacheStore.delete(_adminCacheKey);
  }

  Future<String> _fetchVersion() async {
    try {
      final response = await _remote.fetchActiveQuickOffers();
      return response.length.toString();
    } catch (_) {
      return '';
    }
  }

  Future<QuickOffersCacheEntry?> _readCache(String key) async {
    final cached = await _cacheStore.readJson(key);
    if (cached == null) return null;
    final raw = cached.data['offers'] as List<dynamic>?;
    if (raw == null) return null;
    return QuickOffersCacheEntry(
      offers: raw
          .whereType<Map<String, dynamic>>()
          .map((e) => QuickOfferModel.fromJson(e))
          .toList(),
      fetchedAt: cached.savedAt,
      version: (cached.data['version'] as String?) ?? '',
    );
  }

  Future<void> _saveCache(
      String key, List<QuickOfferModel> offers, String version) async {
    await _cacheStore.saveJson(
      key,
      {
        'offers': offers.map((o) => o.toJson()).toList(),
        'version': version,
      },
      DateTime.now(),
    );
  }
}
