import '../../../../l10n/l10n_global.dart';
import '../../../../core/localization/content_language.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../../../../core/cache/cache_policy.dart';
import '../../../../core/cache/cache_store.dart';
import '../datasources/quick_offers_remote_datasource.dart';
import '../models/quick_offer_model.dart';

final quickOffersRepositoryProvider = Provider<QuickOffersRepository>((ref) {
  ref.watch(contentLanguageProvider);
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
  final DateTime? nextRefreshAt;
  final String source;

  const CachedDataState({
    required this.data,
    this.isStale = false,
    required this.fetchedAt,
    this.nextRefreshAt,
    this.source = 'server',
  });
}

class QuickOffersCacheEntry {
  final List<QuickOfferModel> offers;
  final DateTime fetchedAt;
  final String version;
  final DateTime? serverTime;
  final DateTime? nextRefreshAt;

  const QuickOffersCacheEntry({
    required this.offers,
    required this.fetchedAt,
    required this.version,
    this.serverTime,
    this.nextRefreshAt,
  });
}

class QuickOffersRepository {
  final QuickOffersRemoteDatasource _remote;
  final CacheStore _cacheStore;
  final Logger _logger = Logger();
  static const Duration _ttl = Duration(seconds: 10);

  QuickOffersRepository(this._remote, this._cacheStore);

  /// Active offers are localized, so each language has its own entry.
  static String _activeKey(ContentRequestContext ctx) => CachePolicy.key(
    CacheKey.homeDeals,
    language: ctx.languageCode,
    suffix: 'quick_offers_active',
  );

  static const _adminCacheKey = 'quick_offers_admin';

  /// Returns active offers with stale-tracking.
  /// Uses server version to avoid re-fetching when data hasn't changed.
  Future<CachedDataState<List<QuickOfferModel>>> getActiveQuickOffers({
    bool forceRefresh = false,
    ContentRequestContext? context,
  }) async {
    final ctx = context ?? ContentLanguage.capture();
    final activeKey = _activeKey(ctx);
    if (!forceRefresh) {
      final cached = await _readCache(activeKey);
      if (cached != null && cached.fetchedAt.isBefore(DateTime.now())) {
        final nextRefreshPassed =
            cached.nextRefreshAt != null &&
            !DateTime.now().toUtc().isBefore(cached.nextRefreshAt!);
        // Within TTL → serve immediately
        if (!nextRefreshPassed &&
            DateTime.now().difference(cached.fetchedAt) <= _ttl) {
          _logger.d('[QuickOffers] Serving active from cache (within TTL)');
          return CachedDataState(
            data: cached.offers,
            fetchedAt: cached.fetchedAt,
            nextRefreshAt: cached.nextRefreshAt,
            source: 'cache',
          );
        }

        // TTL expired → check version endpoint (lightweight)
        try {
          final versionResult = await _remote.fetchQuickOffersVersion();
          final versionRefreshPassed =
              versionResult.nextRefreshAt != null &&
              !DateTime.now().toUtc().isBefore(versionResult.nextRefreshAt!);
          if (!nextRefreshPassed &&
              !versionRefreshPassed &&
              cached.version == versionResult.version) {
            _logger.d(
              '[QuickOffers] Cache version matches server (${cached.version}), serving cached',
            );
            return CachedDataState(
              data: cached.offers,
              fetchedAt: cached.fetchedAt,
              nextRefreshAt: cached.nextRefreshAt,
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
            nextRefreshAt: cached.nextRefreshAt,
            source: 'stale_cache',
          );
        }
      }
    }

    // Fetch from server
    try {
      final result = await _remote.fetchActiveQuickOffersResult(
        forceRefresh: forceRefresh,
      );
      final validated = _filterActiveOffers(result.offers);
      // Only store the answer if the language is still the one it was
      // requested for; otherwise it could land under the wrong key.
      if (ctx.isCurrent) {
        await _saveCache(
          activeKey,
          validated,
          result.version,
          serverTime: result.serverTime,
          nextRefreshAt: result.nextRefreshAt,
          locale: ctx.languageCode,
        );
      }
      _logger.d(
        '[QuickOffers] Fetched ${validated.length} active offers from server (version=${result.version})',
      );
      return CachedDataState(
        data: validated,
        fetchedAt: DateTime.now(),
        nextRefreshAt: result.nextRefreshAt,
        source: 'server',
      );
    } catch (e) {
      _logger.e('[QuickOffers] Server fetch failed: $e');
      if (forceRefresh) {
        _logger.w(
          '[QuickOffers] Forced refresh failed; stale offers are hidden.',
        );
        return CachedDataState(
          data: const <QuickOfferModel>[],
          isStale: true,
          fetchedAt: DateTime.now(),
          source: 'server_unavailable',
        );
      }
      final cached = await _readCache(activeKey);
      if (cached != null) {
        _logger.d('[QuickOffers] Falling back to stale cache');
        return CachedDataState(
          data: cached.offers,
          isStale: true,
          fetchedAt: cached.fetchedAt,
          nextRefreshAt: cached.nextRefreshAt,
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
          nextRefreshAt: cached.nextRefreshAt,
          source: 'cache',
        );
      }
    }

    try {
      final result = await _remote.fetchAdminQuickOffersResult(
        forceRefresh: forceRefresh,
      );
      final validated = _filterValidOffers(result.offers);
      await _saveCache(
        _adminCacheKey,
        validated,
        result.version,
        serverTime: result.serverTime,
        nextRefreshAt: result.nextRefreshAt,
      );
      _logger.d(
        '[QuickOffers] Fetched ${validated.length} admin offers from server',
      );
      return CachedDataState(
        data: validated,
        fetchedAt: DateTime.now(),
        nextRefreshAt: result.nextRefreshAt,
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
          nextRefreshAt: cached.nextRefreshAt,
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
    _logger.d(
      '[QuickOffers] Created offer #${offer.id} for product $productId',
    );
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
        appL10n.theSelectedProductIsInvalidChoose,
      );
    }
    if (productName.trim().isEmpty) {
      throw QuickOfferValidationException(
        'productName',
        appL10n.theProductNameCannotBeEmpty,
      );
    }
    if (regularPrice <= 0) {
      throw QuickOfferValidationException(
        'regularPrice',
        appL10n.theOriginalPriceMustBeGreater,
      );
    }
    if (salePrice <= 0) {
      throw QuickOfferValidationException(
        'salePrice',
        appL10n.theOfferPriceMustBeGreater,
      );
    }
    if (salePrice >= regularPrice) {
      throw QuickOfferValidationException(
        'salePrice',
        appL10n.theOfferPriceMustBeLower,
      );
    }
    if (discountType != 'fixed' && discountType != 'percentage') {
      throw QuickOfferValidationException(
        'discountType',
        appL10n.theDiscountTypeMustBeFixed,
      );
    }
    if (!startsAt.isBefore(endsAt)) {
      throw QuickOfferValidationException(
        'dates',
        appL10n.theStartDateMustBeBefore,
      );
    }
    if (stockScope != 'all' && stockScope != 'in_stock_only') {
      throw QuickOfferValidationException(
        'stockScope',
        appL10n.invalidStockRange,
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
    await _cacheStore.deleteAll(
      CachePolicy.keysForAllLanguages(
        CacheKey.homeDeals,
        suffix: 'quick_offers_active',
      ),
    );
    await _cacheStore.delete(_adminCacheKey);
    _logger.d('[QuickOffers] Hive cache cleared');
  }

  Future<void> forceInvalidateActive() async {
    await _cacheStore.deleteAll(
      CachePolicy.keysForAllLanguages(
        CacheKey.homeDeals,
        suffix: 'quick_offers_active',
      ),
    );
    _logger.d('[QuickOffers] Active offers cache invalidated');
  }

  Future<CachedDataState<List<QuickOfferModel>>> forceFetchActive() async {
    await forceInvalidateActive();
    return getActiveQuickOffers(forceRefresh: true);
  }

  Future<bool> hasActiveVersionChanged() async {
    final cached = await _readCache(_activeKey(ContentLanguage.capture()));
    final server = await _remote.fetchQuickOffersVersion(forceRefresh: true);
    if (cached == null) {
      return true;
    }
    return cached.version != server.version ||
        (server.nextRefreshAt != null &&
            !DateTime.now().toUtc().isBefore(server.nextRefreshAt!));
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
        _logger.w('[QuickOffers] Filtered invalid offer #${offer.id}: $e');
      }
    }
    return valid;
  }

  List<QuickOfferModel> _filterActiveOffers(List<QuickOfferModel> offers) {
    return _filterValidOffers(offers)
        .where(
          (offer) =>
              offer.isActive &&
              offer.status == 'active' &&
              offer.endsAt.isAfter(DateTime.now().toUtc()) &&
              offer.isCurrentlyActive,
        )
        .toList(growable: false);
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
      nextRefreshAt: _parseNullableDate(cached.data['next_refresh_at']),
    );
  }

  Future<void> _saveCache(
    String key,
    List<QuickOfferModel> offers,
    String version, {
    DateTime? serverTime,
    DateTime? nextRefreshAt,
    String? locale,
  }) async {
    await _cacheStore.saveJsonWithMeta(
      key,
      {
        'offers': offers.map((o) => o.toJson()).toList(),
        'version': version,
        'next_refresh_at': nextRefreshAt?.toUtc().toIso8601String(),
      },
      locale: locale,
      savedAt: DateTime.now(),
      version: version,
      serverTime: serverTime,
      ttlSeconds: _ttl.inSeconds,
      source: 'server',
    );
  }

  DateTime? _parseNullableDate(dynamic value) {
    final raw = (value ?? '').toString().trim();
    if (raw.isEmpty) {
      return null;
    }
    return DateTime.tryParse(raw)?.toUtc();
  }
}
