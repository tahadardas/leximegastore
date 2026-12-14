import '../localization/content_language.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

import 'cache_value_normalizer.dart';

final cacheStoreProvider = Provider<CacheStore>((ref) {
  return CacheStore.instance;
});

/// Extended cache entry with version, serverTime, and source tracking.
class CachedJsonEntry {
  final Map<String, dynamic> data;
  final DateTime savedAt;
  final String version;
  final DateTime? serverTime;
  final int? ttlSeconds;
  final String source;

  const CachedJsonEntry({
    required this.data,
    required this.savedAt,
    this.version = '',
    this.serverTime,
    this.ttlSeconds,
    this.source = 'cache',
  });

  bool isFresh(Duration ttl) {
    return DateTime.now().difference(savedAt) <= ttl;
  }

  bool isExpired(Duration ttl) {
    return !isFresh(ttl);
  }

  int get ageSeconds => DateTime.now().difference(savedAt).inSeconds;
}

class CacheStore {
  static const String _boxName = 'lexi_cache_box_v1';
  static final CacheStore instance = CacheStore._();
  final Logger _logger = Logger();

  Box<dynamic>? _box;

  CacheStore._();

  Future<void> init() async {
    _box ??= await Hive.openBox<dynamic>(_boxName);
  }

  /// Save with full metadata including version and serverTime.
  Future<void> saveJsonWithMeta(
    String key,
    Map<String, dynamic> data, {
    required DateTime savedAt,
    String version = '',
    DateTime? serverTime,
    int? ttlSeconds,
    String source = 'server',
  }) async {
    await init();
    final entry = <String, dynamic>{
      'data': CacheValueNormalizer.normalizeMap(data),
      'saved_at': savedAt.toIso8601String(),
      'version': version,
      'source': source,
    };
    if (serverTime != null) {
      entry['server_time'] = serverTime.toIso8601String();
    }
    if (ttlSeconds != null) {
      entry['ttl_seconds'] = ttlSeconds;
    }
    await _box!.put(key, entry);
    _logger.d('[CacheStore] Saved key=$key source=$source version=$version');
  }

  /// Legacy save (kept for backward compatibility).
  Future<void> saveJson(
    String key,
    Map<String, dynamic> data,
    DateTime savedAt,
  ) async {
    await saveJsonWithMeta(key, data, savedAt: savedAt, source: 'server');
  }

  /// Read with full metadata extraction.
  Future<CachedJsonEntry?> readJsonWithMeta(String key) async {
    await init();
    final raw = _box!.get(key);
    if (raw is! Map) {
      return null;
    }

    final map = raw.map((k, v) => MapEntry(k.toString(), v));
    final dataRaw = map['data'];
    if (dataRaw is! Map) {
      return null;
    }

    final savedAtRaw = (map['saved_at'] ?? '').toString().trim();
    final savedAt = DateTime.tryParse(savedAtRaw);
    if (savedAt == null) {
      return null;
    }

    final version = (map['version'] ?? '').toString();
    final source = (map['source'] ?? 'cache').toString();

    DateTime? serverTime;
    final stRaw = (map['server_time'] ?? '').toString().trim();
    if (stRaw.isNotEmpty) {
      serverTime = DateTime.tryParse(stRaw);
    }

    int? ttlSeconds;
    if (map['ttl_seconds'] is int) {
      ttlSeconds = map['ttl_seconds'] as int;
    }

    return CachedJsonEntry(
      data: dataRaw.map((k, v) => MapEntry(k.toString(), v)),
      savedAt: savedAt,
      version: version,
      serverTime: serverTime,
      ttlSeconds: ttlSeconds,
      source: source,
    );
  }

  /// Legacy read (returns basic CachedJsonEntry with version/source).
  Future<CachedJsonEntry?> readJson(String key) async {
    final entry = await readJsonWithMeta(key);
    if (entry == null) return null;
    // Ensure backward compat: return entry even without extended fields
    return entry;
  }

  Future<bool> isFresh(String key, Duration ttl) async {
    final item = await readJson(key);
    if (item == null) {
      return false;
    }
    return item.isFresh(ttl);
  }

  Future<bool> isExpired(String key, Duration ttl) async {
    final item = await readJson(key);
    if (item == null) {
      return true;
    }
    return item.isExpired(ttl);
  }

  Future<void> delete(String key) async {
    await init();
    // Invalidate every language variant of the entry.
    final base = key.endsWith(ContentLanguage.englishCacheSuffix)
        ? key.substring(
            0,
            key.length - ContentLanguage.englishCacheSuffix.length,
          )
        : key;
    await _box!.deleteAll([base, '$base${ContentLanguage.englishCacheSuffix}']);
    _logger.d('[CacheStore] Deleted key=$base');
  }

  Future<void> deleteByPrefix(String prefix) async {
    await init();
    final normalizedPrefix = prefix.trim();
    if (normalizedPrefix.isEmpty) {
      return;
    }

    final keys = _box!.keys
        .where((key) => key.toString().startsWith(normalizedPrefix))
        .toList(growable: false);
    if (keys.isEmpty) {
      return;
    }
    await _box!.deleteAll(keys);
    _logger.d(
      '[CacheStore] Deleted ${keys.length} keys with prefix=$normalizedPrefix',
    );
  }

  Future<void> clear() async {
    await init();
    await _box!.clear();
    _logger.d('[CacheStore] Cleared all cache');
  }
}
