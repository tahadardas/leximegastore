import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

import 'cache_policy.dart';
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

  /// Language the data was requested in (`ar`/`en`), empty for entries that
  /// are not language specific.
  final String locale;
  final String schema;

  const CachedJsonEntry({
    required this.data,
    required this.savedAt,
    this.version = '',
    this.serverTime,
    this.ttlSeconds,
    this.source = 'cache',
    this.locale = '',
    this.schema = '',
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
  static const String _migrationKey = '__catalog_cache_schema';

  /// Prefixes of content keys written before the language-explicit namespace.
  /// Only these are removed; every other entry in the box is left alone.
  static final List<String> _legacyContentPrefixes = <String>[
    for (final key in CacheKey.values) key.name,
    'shipping:cities',
    'quick_offers',
    'details:',
  ];
  static final CacheStore instance = CacheStore._();
  final Logger _logger = Logger();

  Box<dynamic>? _box;

  CacheStore._();

  /// Closes the box so the next [init] opens it again and re-runs the legacy
  /// quarantine. For tests only.
  @visibleForTesting
  Future<void> resetForTest() async {
    await _box?.close();
    _box = null;
  }

  Future<void> init() async {
    if (_box != null) {
      return;
    }
    _box = await Hive.openBox<dynamic>(_boxName);
    await _quarantineLegacyContent();
  }

  /// One time: delete content cached under language-ambiguous keys. Nothing
  /// is copied into the new namespace, because an old entry cannot be proven
  /// to be in the language its key suggests.
  Future<void> _quarantineLegacyContent() async {
    final box = _box!;
    if (box.get(_migrationKey) == CachePolicy.schemaVersion) {
      return;
    }
    final obsolete = box.keys
        .where((key) {
          final name = key.toString();
          if (name == _migrationKey ||
              name.startsWith('${CachePolicy.namespace}:')) {
            return false;
          }
          return _legacyContentPrefixes.any(name.startsWith);
        })
        .toList(growable: false);
    if (obsolete.isNotEmpty) {
      await box.deleteAll(obsolete);
    }
    await box.put(_migrationKey, CachePolicy.schemaVersion);
    _logger.d('[CacheStore] Quarantined ${obsolete.length} legacy keys');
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
    String? locale,
  }) async {
    await init();
    final entry = <String, dynamic>{
      'data': CacheValueNormalizer.normalizeMap(data),
      'saved_at': savedAt.toIso8601String(),
      'version': version,
      'source': source,
      'locale': locale ?? CachePolicy.languageOfKey(key) ?? '',
      'schema': CachePolicy.schemaVersion,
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
  ///
  /// An entry is rejected when the language it was saved for is not the
  /// language in its key, so content in the wrong language can never be
  /// returned for a request.
  Future<CachedJsonEntry?> readJsonWithMeta(String key) async {
    await init();
    final raw = _box!.get(key);
    if (raw is! Map) {
      return null;
    }

    final map = raw.map((k, v) => MapEntry(k.toString(), v));
    final keyLanguage = CachePolicy.languageOfKey(key);
    final storedLocale = (map['locale'] ?? '').toString();
    if (keyLanguage != null &&
        (storedLocale != keyLanguage ||
            (map['schema'] ?? '').toString() != CachePolicy.schemaVersion)) {
      return null;
    }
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
      locale: storedLocale,
      schema: (map['schema'] ?? '').toString(),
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
    await _box!.delete(key);
    _logger.d('[CacheStore] Deleted key=$key');
  }

  /// Delete several keys, for example the same entry in every language.
  Future<void> deleteAll(Iterable<String> keys) async {
    await init();
    await _box!.deleteAll(keys.toList(growable: false));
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
