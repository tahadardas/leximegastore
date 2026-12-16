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
  static const String _cacheKey = 'lexi_public_brands_cache_v1';
  static const String _versionKey = 'lexi_brands_cache_version';

  final DioClient _client;

  BrandsRemoteDataSource({required DioClient client}) : _client = client;

  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
    await prefs.remove('$_cacheKey${ContentLanguage.englishCacheSuffix}');
    await prefs.remove(_versionKey);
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

  Future<List<BrandModel>> getBrands({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final localVersion = prefs.getInt(_versionKey) ?? 0;

    if (!forceRefresh) {
      final cached = await _readCachedBrands();
      if (cached != null) {
        unawaited(_refreshCacheIfChanged(localVersion));
        return cached;
      }
    }

    return _fetchAndCacheBrands(
      prefs: prefs,
      localVersion: localVersion,
      forceRefresh: forceRefresh,
    );
  }

  Future<List<BrandModel>> _fetchAndCacheBrands({
    required SharedPreferences prefs,
    required int localVersion,
    required bool forceRefresh,
    int? knownLatestVersion,
  }) async {
    var latestVersion = knownLatestVersion ?? localVersion;
    final hasConnection = knownLatestVersion != null || await _hasConnection();
    if (hasConnection && knownLatestVersion == null) {
      latestVersion = await getBrandsVersion();
      forceRefresh = forceRefresh || latestVersion != localVersion;
    }

    try {
      final response = await _client.get(
        Endpoints.brands(),
        queryParameters: forceRefresh ? const {'nocache': 1} : null,
        options: Options(extra: const {'requiresAuth': false}),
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
      await _saveCachedBrands(brands);
      await prefs.setInt(_versionKey, latestVersion);
      if (kDebugMode) {
        debugPrint(
          '[BrandsRemoteDataSource] fetched ${brands.length} brands (version: $latestVersion)',
        );
      }
      return brands;
    } catch (e) {
      final cached = await _readCachedBrands();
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

  Future<void> _refreshCacheIfChanged(int localVersion) async {
    try {
      if (!await _hasConnection()) {
        return;
      }

      final latestVersion = await getBrandsVersion();
      if (latestVersion == localVersion) {
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await _fetchAndCacheBrands(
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

  Future<int> getBrandsVersion() async {
    try {
      final response = await _client.get(
        Endpoints.brandsVersion(),
        options: Options(extra: const {'requiresAuth': false}),
      );

      final data = response.data;
      final extracted = extractMap(data);
      return int.tryParse(extracted['version']?.toString() ?? '') ?? 1;
    } catch (e) {
      return 1;
    }
  }

  Future<List<BrandModel>?> _readCachedBrands() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_cacheKey${ContentLanguage.cacheSuffix}');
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

  Future<void> _saveCachedBrands(List<BrandModel> brands) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      brands.map((brand) => brand.toJson()).toList(growable: false),
    );
    await prefs.setString('$_cacheKey${ContentLanguage.cacheSuffix}', encoded);
  }
}
