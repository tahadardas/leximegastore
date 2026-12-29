import '../../../../core/localization/content_language.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/constants/endpoints.dart';
import '../../../../core/cache/cache_store.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/safe_parsers.dart';
import '../../domain/entities/shipping_settings.dart';
import '../models/city_model.dart';

final shippingRemoteDatasourceProvider = Provider<ShippingRemoteDatasource>((
  ref,
) {
  final dio = ref.watch(dioClientProvider);
  ref.watch(contentLanguageProvider);
  return ShippingRemoteDatasourceImpl(
    dioClient: dio,
    cacheStore: ref.watch(cacheStoreProvider),
  );
});

abstract class ShippingRemoteDatasource {
  Future<List<CityModel>> getCities();
  Future<ShippingSettings> getShippingSettings();
  Future<double> getShippingRate(String cityId, {double? cartSubtotal});
}

class ShippingRemoteDatasourceImpl implements ShippingRemoteDatasource {
  static String _citiesCacheKey(ContentRequestContext ctx) =>
      'shipping:cities:v2:${ctx.languageCode}';
  static const Duration _citiesDiskTtl = Duration(hours: 24);
  static const Duration _citiesMemoryTtl = Duration(minutes: 20);
  static const Duration _shippingRateTtl = Duration(minutes: 10);

  final DioClient _dioClient;
  final CacheStore _cacheStore;

  // Memory cache and in-flight request are kept per language, so a request
  // for one language can never serve or populate the other.
  final Map<String, List<CityModel>> _citiesMemoryCache =
      <String, List<CityModel>>{};
  final Map<String, DateTime> _citiesMemoryCachedAt = <String, DateTime>{};
  final Map<String, Future<List<CityModel>>> _citiesInFlight =
      <String, Future<List<CityModel>>>{};
  final Map<String, _ShippingRateCacheEntry> _rateCache =
      <String, _ShippingRateCacheEntry>{};

  ShippingRemoteDatasourceImpl({
    required DioClient dioClient,
    required CacheStore cacheStore,
  }) : _dioClient = dioClient,
       _cacheStore = cacheStore;

  @override
  Future<List<CityModel>> getCities() async {
    final ctx = ContentLanguage.capture();
    final lang = ctx.languageCode;
    final now = DateTime.now();
    final memory = _citiesMemoryCache[lang];
    final memoryAt = _citiesMemoryCachedAt[lang];
    if (memory != null &&
        memoryAt != null &&
        now.difference(memoryAt) <= _citiesMemoryTtl) {
      return memory;
    }

    final inFlight = _citiesInFlight[lang];
    if (inFlight != null) {
      return inFlight;
    }

    final future = _loadCities(now, ctx);
    _citiesInFlight[lang] = future;
    try {
      return await future;
    } finally {
      if (identical(_citiesInFlight[lang], future)) {
        _citiesInFlight.remove(lang);
      }
    }
  }

  @override
  Future<ShippingSettings> getShippingSettings() async {
    try {
      final response = await _dioClient.get(
        Endpoints.shippingSettings(),
        options: Options(extra: const {'requiresAuth': false}),
        contentContext: ContentLanguage.capture(),
      );
      return ShippingSettings.fromJson(extractMap(response.data));
    } catch (_) {
      return ShippingSettings.fallback();
    }
  }

  @override
  Future<double> getShippingRate(String cityId, {double? cartSubtotal}) async {
    final normalizedCityId = cityId.trim();
    if (normalizedCityId.isEmpty) {
      return 0.0;
    }

    final now = DateTime.now();
    final cacheKey = cartSubtotal == null
        ? normalizedCityId
        : '$normalizedCityId:${cartSubtotal.toStringAsFixed(2)}';
    final cached = _rateCache[cacheKey];
    if (cached != null && now.difference(cached.savedAt) <= _shippingRateTtl) {
      return cached.rate;
    }

    try {
      final response = await _dioClient.get(
        Endpoints.shippingRate(),
        queryParameters: {
          'city_id': normalizedCityId,
          'cart_subtotal': ?cartSubtotal,
        },
        options: Options(extra: const {'requiresAuth': false}),
      );

      final map = extractMap(response.data);
      final rate = parseDouble(
        map['rate'] ?? map['price'] ?? map['shipping_rate'],
      );
      final freeShippingApplied =
          map['free_shipping_applied'] == true ||
          map['free_shipping_applied']?.toString() == '1' ||
          map['free_shipping_applied']?.toString().toLowerCase() == 'true';
      if (rate > 0) {
        _rateCache[cacheKey] = _ShippingRateCacheEntry(
          rate: rate,
          savedAt: now,
        );
        return rate;
      }

      _rateCache[cacheKey] = _ShippingRateCacheEntry(rate: rate, savedAt: now);
      if (freeShippingApplied) {
        return 0.0;
      }
      final local = _resolveLocalCityPrice(normalizedCityId);
      return local > 0 ? local : rate;
    } catch (_) {
      final stale = _rateCache[cacheKey];
      if (stale != null && stale.rate > 0) {
        return stale.rate;
      }
      final local = _resolveLocalCityPrice(normalizedCityId);
      if (local > 0) {
        return local;
      }
      rethrow;
    }
  }

  Future<List<CityModel>> _loadCities(
    DateTime now,
    ContentRequestContext ctx,
  ) async {
    final diskCache = await _readCachedCities(ctx);
    if (diskCache != null &&
        now.difference(diskCache.savedAt) <= _citiesDiskTtl &&
        diskCache.rows.isNotEmpty) {
      _rememberCities(diskCache.rows, diskCache.savedAt, ctx);
      return diskCache.rows;
    }

    try {
      final remoteRows = await _fetchRemoteCities(ctx);
      if (remoteRows.isNotEmpty) {
        await _saveCitiesCache(remoteRows, now, ctx);
        _rememberCities(remoteRows, now, ctx);
        return remoteRows;
      }
    } catch (_) {
      // Fall through to stale cache/fallback.
    }

    if (diskCache != null && diskCache.rows.isNotEmpty) {
      _rememberCities(diskCache.rows, diskCache.savedAt, ctx);
      return diskCache.rows;
    }

    final fallback = _fallbackCities();
    _rememberCities(fallback, now, ctx);
    return fallback;
  }

  Future<List<CityModel>> _fetchRemoteCities(ContentRequestContext ctx) async {
    final response = await _dioClient.get(
      Endpoints.shippingCities(),
      options: Options(extra: const {'requiresAuth': false}),
      contentContext: ctx,
    );

    final list = extractList(response.data);
    return list
        .whereType<Map>()
        .map(
          (e) => CityModel.fromJson(
            e.map((key, value) => MapEntry(key.toString(), value)),
          ),
        )
        .toList(growable: false);
  }

  Future<_CachedCities?> _readCachedCities(ContentRequestContext ctx) async {
    final cached = await _cacheStore.readJson(_citiesCacheKey(ctx));
    if (cached == null) {
      return null;
    }

    final rawRows = cached.data['rows'];
    if (rawRows is! List) {
      return null;
    }

    final rows = <CityModel>[];
    for (final raw in rawRows) {
      if (raw is! Map) {
        continue;
      }
      rows.add(
        CityModel.fromJson(raw.map((key, value) => MapEntry('$key', value))),
      );
    }
    if (rows.isEmpty) {
      return null;
    }
    return _CachedCities(rows: rows, savedAt: cached.savedAt);
  }

  Future<void> _saveCitiesCache(
    List<CityModel> rows,
    DateTime now,
    ContentRequestContext ctx,
  ) async {
    await _cacheStore.saveJsonWithMeta(
      _citiesCacheKey(ctx),
      {
        'rows': rows
            .map(
              (city) => <String, dynamic>{
                'id': city.id,
                'name': city.name,
                'price': city.price,
              },
            )
            .toList(growable: false),
      },
      savedAt: now,
      locale: ctx.languageCode,
    );
  }

  void _rememberCities(
    List<CityModel> rows,
    DateTime savedAt,
    ContentRequestContext ctx,
  ) {
    _citiesMemoryCache[ctx.languageCode] = List<CityModel>.unmodifiable(rows);
    _citiesMemoryCachedAt[ctx.languageCode] = savedAt;
  }

  double _resolveLocalCityPrice(String cityId) {
    final rows = _citiesMemoryCache[ContentLanguage.capture().languageCode];
    if (rows == null || rows.isEmpty) {
      return 0.0;
    }
    for (final city in rows) {
      if (city.id == cityId) {
        return city.price;
      }
    }
    return 0.0;
  }

  List<CityModel> _fallbackCities() {
    return const <CityModel>[
      CityModel(id: '1', name: 'دمشق', price: 5000),
      CityModel(id: '2', name: 'حلب', price: 8000),
      CityModel(id: '3', name: 'حمص', price: 6000),
    ];
  }
}

class _CachedCities {
  final List<CityModel> rows;
  final DateTime savedAt;

  const _CachedCities({required this.rows, required this.savedAt});
}

class _ShippingRateCacheEntry {
  final double rate;
  final DateTime savedAt;

  const _ShippingRateCacheEntry({required this.rate, required this.savedAt});
}
