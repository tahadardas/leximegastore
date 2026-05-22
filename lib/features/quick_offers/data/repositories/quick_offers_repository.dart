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

/// Data state wrapper that distinguishes fresh vs stale data.
class CachedDataState<T> {
  final T data;
  final bool isStale;
  final DateTime fetchedAt;
  final String source;

  const CachedDataState({
    required this.data,
    this.isStale = false,
    required this.fetchedAt,
    this.source = 'server',
  });
}

class QuickOffersCacheEntry {
  final List<QuickOfferModel> offers;
  final DateTime fetchedAt;
  final String version;
  final DateTime? serverTime;

  const QuickOffersCacheEntry({
    required this.offers,
    required this.fetchedAt,
    required this.version,
    this.serverTime,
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

  /// Returns active offers with stale-tracking.
  /// Uses server version to avoid re-fetching when data hasn't changed.
  Future<CachedDataState<List<QuickOfferModel>>> getActiveQuickOffers({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = await _readCache(_activeCacheKey);
      if (cached != null && cached.fetchedAt.isBefore(DateTime.now())) {
        // Within TTL → serve immediately
        if (DateTime.now().difference(cached.fetchedAt) <= _ttl) {
          _logger.d('[QuickOffers] Serving active from cache (within TTL)');
          return CachedDataState(
            data: cached.offers,
            fetchedAt: cached.fetchedAt,
            source: 'cache',
          );
        }

        // TTL expired → check version endpoint (lightweight)
        try {
          final versionResult = await _remote.fetchQuickOffersVersion();
          if (cached.version == versionResult.version) {
            _logger.d(
              '[QuickOffers] Cache version matches server (${cached.version}), serving cached',
            );
            return CachedDataState(
              data: cached.offers,
              fetchedAt: cached.fetchedAt,
              source: 'cache',
            );
          }
          _logger.d(
            '[QuickOffers] Cache version ${cached.version} != server version ${versionResult.version}, fetching fresh',
          );
        } catch (e) {
          _logger.e('[QuickOffers] Version check failed: $e, serving stale');
          return CachedDataState(
            data: cached.offers,
            isStale: true,
            fetchedAt: cached.fetchedAt,
            source: 'stale_cache',
          );
        }
      }
    }

    // Fetch from server
    try {
      final result = await _remote.fetchActiveQuickOffersResult();
      final validated = _filterValidOffers(result.offers);
      await _saveCache(_activeCacheKey, validated, result.version,
          serverTime: result.serverTime);
      _logger.d(
        '[QuickOffers] Fetched ${validated.length} active offers from server (version=${result.version})',
      );
      return CachedDataState(
        data: validated,
        fetchedAt: DateTime.now(),
        source: 'server',
      );
    } catch (e) {
      _logger.e('[QuickOffers] Server fetch failed: $e');
      final cached = await _readCache(_activeCacheKey);
      if (cached != null) {
        _logger.d('[QuickOffers] Falling back to stale cache');
        return CachedDataState(
          data: cached.offers,
          isStale: true,
          fetchedAt: cached.fetchedAt,
          source: 'stale_cache',
        );
      }
      rethrow;
    }
  }

  /// Returns admin offers with stale-tracking.
  Future<CachedDataState<List<QuickOfferModel>>> getAdminQuickOffers({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = await _readCache(_adminCacheKey);
      if (cached != null &&
          DateTime.now().difference(cached.fetchedAt) <= _ttl) {
        _logger.d('[QuickOffers] Serving admin from cache (within TTL)');
        return CachedDataState(
          data: cached.offers,
          fetchedAt: cached.fetchedAt,
          source: 'cache',
        );
      }
    }

    try {
      final result = await _remote.fetchAdminQuickOffersResult();
      final validated = _filterValidOffers(result.offers);
      await _saveCache(_adminCacheKey, validated, result.version,
          serverTime: result.serverTime);
      _logger.d(
        '[QuickOffers] Fetched ${validated.length} admin offers from server',
      );
      return CachedDataState(
        data: validated,
        fetchedAt: DateTime.now(),
        source: 'server',
      );
    } catch (e) {
      _logger.e('[QuickOffers] Admin fetch failed: $e');
      final cached = await _readCache(_adminCacheKey);
      if (cached != null) {
        return CachedDataState(
          data: cached.offers,
          isStale: true,
          fetchedAt: cached.fetchedAt,
          source: 'stale_cache',
        );
      }
      rethrow;
    }
  }

  /// Legacy getter that returns just the list (hides staled-ness).
  Future<List<QuickOfferModel>> getActiveQuickOffersLegacy({
    bool forceRefresh = false,
  }) async {
    final result = await getActiveQuickOffers(forceRefresh: forceRefresh);
    return result.data;
  }

  /// Legacy getter for admin.
  Future<List<QuickOfferModel>> getAdminQuickOffersLegacy({
    bool forceRefresh = false,
  }) async {
    final result = await getAdminQuickOffers(forceRefresh: forceRefresh);
    return result.data;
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
    _validateCreatePayload(
      productId: productId,
      productName: productName,
      regularPrice: regularPrice,
      salePrice: salePrice,
      discountType: discountType,
      startsAt: startsAt,
      endsAt: endsAt,
      stockScope: stockScope,
    );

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

  /// Validates create payload before sending to server.
  /// Throws [QuickOfferValidationException] with Arabic message on invalid input.
  void _validateCreatePayload({
    required int productId,
    required String productName,
    required double regularPrice,
    required double salePrice,
    required String discountType,
    required DateTime startsAt,
    required DateTime endsAt,
    required String stockScope,
  }) {
    if (productId <= 0) {
      throw QuickOfferValidationException(
        'productId',
        'المنتج المحدد غير صالح. يرجى اختيار منتج صحيح.',
      );
    }
    if (productName.trim().isEmpty) {
      throw QuickOfferValidationException(
        'productName',
        'اسم المنتج لا يمكن أن يكون فارغاً.',
      );
    }
    if (regularPrice <= 0) {
      throw QuickOfferValidationException(
        'regularPrice',
        'السعر الأصلي يجب أن يكون أكبر من الصفر.',
      );
    }
    if (salePrice <= 0) {
      throw QuickOfferValidationException(
        'salePrice',
        'سعر العرض يجب أن يكون أكبر من الصفر.',
      );
    }
    if (salePrice >= regularPrice) {
      throw QuickOfferValidationException(
        'salePrice',
        'سعر العرض يجب أن يكون أقل من السعر الأصلي.',
      );
    }
    if (discountType != 'fixed' && discountType != 'percentage') {
      throw QuickOfferValidationException(
        'discountType',
        'نوع الخصم يجب أن يكون "fixed" أو "percentage".',
      );
    }
    if (!startsAt.isBefore(endsAt)) {
      throw QuickOfferValidationException(
        'dates',
        'تاريخ البدء يجب أن يكون قبل تاريخ الانتهاء.',
      );
    }
    if (stockScope != 'all' && stockScope != 'in_stock_only') {
      throw QuickOfferValidationException(
        'stockScope',
        'نطاق المخزون غير صالح.',
      );
    }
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
    _logger.d('[QuickOffers] Hive cache cleared');
  }

  /// Filter out invalid offers, logging warnings for each.
  List<QuickOfferModel> _filterValidOffers(List<QuickOfferModel> offers) {
    final valid = <QuickOfferModel>[];
    for (final offer in offers) {
      try {
        // Re-validate through the strict factory
        QuickOfferModel.fromJson(offer.toJson());
        valid.add(offer);
      } on QuickOfferValidationException catch (e) {
        _logger.w(
          '[QuickOffers] Filtered invalid offer #${offer.id}: $e',
        );
      }
    }
    return valid;
  }

  Future<QuickOffersCacheEntry?> _readCache(String key) async {
    final cached = await _cacheStore.readJsonWithMeta(key);
    if (cached == null) return null;
    final raw = cached.data['offers'] as List<dynamic>?;
    if (raw == null) return null;

    List<QuickOfferModel> offers;
    try {
      offers = raw
          .whereType<Map<String, dynamic>>()
          .map((e) => QuickOfferModel.fromJson(e))
          .toList();
    } on QuickOfferValidationException catch (e) {
      _logger.w('[QuickOffers] Cache validation error for key=$key: $e');
      return null;
    }

    return QuickOffersCacheEntry(
      offers: offers,
      fetchedAt: cached.savedAt,
      version: cached.version,
      serverTime: cached.serverTime,
    );
  }

  Future<void> _saveCache(
    String key,
    List<QuickOfferModel> offers,
    String version, {
    DateTime? serverTime,
  }) async {
    await _cacheStore.saveJsonWithMeta(
      key,
      {
        'offers': offers.map((o) => o.toJson()).toList(),
        'version': version,
      },
      savedAt: DateTime.now(),
      version: version,
      serverTime: serverTime,
      ttlSeconds: _ttl.inSeconds,
      source: 'server',
    );
  }
}
