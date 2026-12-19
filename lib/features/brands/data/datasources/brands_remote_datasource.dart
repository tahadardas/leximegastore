import '../../../../core/localization/content_language.dart';
import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/constants/endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/brand_model.dart';

final brandsRemoteDataSourceProvider = Provider<BrandsRemoteDataSource>((ref) {
  ref.watch(contentLanguageProvider);
  return BrandsRemoteDataSource(client: ref.watch(dioClientProvider));
});

class BrandsRemoteDataSource {
  static const String _legacyCacheKey = 'lexi_public_brands_cache_v1';
  static const String _legacyVersionKey = 'lexi_brands_cache_version';
  static const String _cachePrefix = 'lexi_brands_cache_v3';

  /// Brands are stored per language, both the list and its version, so an
  /// Arabic list can never be read or saved as the English one.
  static String _cacheKeyFor(ContentRequestContext ctx) =>
      '$_cachePrefix:${ctx.languageCode}:list';
  static String _versionKeyFor(ContentRequestContext ctx) =>
      '$_cachePrefix:${ctx.languageCode}:version';

  final Map<String, Future<void>> _refreshing = <String, Future<void>>{};

  final DioClient _client;

  BrandsRemoteDataSource({required DioClient client}) : _client = client;

  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    for (final language in ContentLanguage.supported) {
      await prefs.remove('$_cachePrefix:$language:list');
      await prefs.remove('$_cachePrefix:$language:version');
    }
    // Language-ambiguous keys from older versions.
    await prefs.remove(_legacyCacheKey);
    await prefs.remove('$_legacyCacheKey@en2');
    await prefs.remove(_legacyVersionKey);
  }

  Future<bool> _hasConnection() async {
    try {
      final connectivity = Connectivity();
      final results = await connectivity.checkConnectivity();
      if (results.isEmpty) {
        return false;
      }
      return results.any((item) => item != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  Future<List<BrandModel>> getBrands({
    bool forceRefresh = false,
    ContentRequestContext? context,
  }) async {
    final ctx = context ?? ContentLanguage.capture();
    final prefs = await SharedPreferences.getInstance();
    // Drop the language-ambiguous legacy list once; it is never migrated.
    if (prefs.containsKey(_legacyCacheKey)) {
      await prefs.remove(_legacyCacheKey);
      await prefs.remove('$_legacyCacheKey@en2');
      await prefs.remove(_legacyVersionKey);
    }
    final localVersion = prefs.getInt(_versionKeyFor(ctx)) ?? 0;

    if (!forceRefresh) {
      final cached = await _readCachedBrands(ctx);
      if (cached != null) {
        unawaited(_refreshCacheIfChanged(localVersion, ctx));
        return cached;
      }
    }

    return _fetchAndCacheBrands(
      ctx: ctx,
      prefs: prefs,
      localVersion: localVersion,
      forceRefresh: forceRefresh,
    );
  }

  Future<List<BrandModel>> _fetchAndCacheBrands({
    required ContentRequestContext ctx,
    required SharedPreferences prefs,
    required int localVersion,
    required bool forceRefresh,
    int? knownLatestVersion,
  }) async {
    var latestVersion = knownLatestVersion ?? localVersion;
    final hasConnection = knownLatestVersion != null || await _hasConnection();
    if (hasConnection && knownLatestVersion == null) {
      latestVersion = await getBrandsVersion(ctx);
      forceRefresh = forceRefresh || latestVersion != localVersion;
    }

    try {
      final response = await _client.get(
        Endpoints.brands(),
        queryParameters: forceRefresh ? const {'nocache': 1} : null,
        options: Options(extra: const {'requiresAuth': false}),
        contentContext: ctx,
      );

      final data = response.data;
      final rawList = extractList(data);
      final brands = <BrandModel>[];
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          brands.add(BrandModel.fromJson(item));
        } else if (item is Map) {
          brands.add(BrandModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      await _saveCachedBrands(brands, ctx);
      await prefs.setInt(_versionKeyFor(ctx), latestVersion);
      if (kDebugMode) {
        debugPrint(
          '[BrandsRemoteDataSource] fetched ${brands.length} brands (version: $latestVersion)',
        );
      }
      return brands;
    } catch (e) {
      if (e is DioException && CancelToken.isCancel(e)) {
        rethrow;
      }
      final cached = await _readCachedBrands(ctx);
      if (cached != null) {
        if (kDebugMode) {
          debugPrint(
            '[BrandsRemoteDataSource] using cached ${cached.length} brands after fetch failure',
          );
        }
        return cached;
      }
      rethrow;
    }
  }

  Future<void> _refreshCacheIfChanged(
    int localVersion,
    ContentRequestContext ctx,
  ) {
    return _refreshing.putIfAbsent(
      ctx.languageCode,
      () => _refreshCacheIfChangedImpl(
        localVersion,
        ctx,
      ).whenComplete(() => _refreshing.remove(ctx.languageCode)),
    );
  }

  Future<void> _refreshCacheIfChangedImpl(
    int localVersion,
    ContentRequestContext ctx,
  ) async {
    try {
      if (!await _hasConnection()) {
        return;
      }

      final latestVersion = await getBrandsVersion(ctx);
      if (latestVersion == localVersion) {
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await _fetchAndCacheBrands(
        ctx: ctx,
        prefs: prefs,
        localVersion: localVersion,
        forceRefresh: true,
        knownLatestVersion: latestVersion,
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint(
          '[BrandsRemoteDataSource] background refresh failed: $error',
        );
      }
    }
  }

  Future<int> getBrandsVersion([ContentRequestContext? context]) async {
    try {
      final response = await _client.get(
        Endpoints.brandsVersion(),
        options: Options(extra: const {'requiresAuth': false}),
        contentContext: context,
      );

      final data = response.data;
      final extracted = extractMap(data);
      return int.tryParse(extracted['version']?.toString() ?? '') ?? 1;
    } catch (e) {
      return 1;
    }
  }

  Future<List<BrandModel>?> _readCachedBrands(ContentRequestContext ctx) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKeyFor(ctx));
      if (raw == null || raw.trim().isEmpty) {
        return null;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return null;
      }
      return decoded
          .whereType<Map>()
          .map((item) => BrandModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveCachedBrands(
    List<BrandModel> brands,
    ContentRequestContext ctx,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      brands.map((brand) => brand.toJson()).toList(growable: false),
    );
    await prefs.setString(_cacheKeyFor(ctx), encoded);
  }
}
