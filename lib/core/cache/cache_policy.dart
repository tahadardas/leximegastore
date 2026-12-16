import '../localization/content_language.dart';

enum CacheKey {
  homeCategories,
  homeDeals,
  homeAdBanners,
  homeProducts,
  categoriesList,
  categoriesStrip,
  productsByCategory,
  productDetails,
}

abstract final class CachePolicy {
  static const Duration _ttl30Minutes = Duration(minutes: 30);
  static const Duration _ttl5Minutes = Duration(minutes: 5);
  static const Duration _ttl45Seconds = Duration(seconds: 45);
  static const Duration _ttl24Hours = Duration(hours: 24);

  static Duration ttl(CacheKey key) {
    return switch (key) {
      CacheKey.homeCategories => _ttl24Hours,
      CacheKey.homeDeals => _ttl45Seconds,
      CacheKey.homeAdBanners => _ttl30Minutes,
      CacheKey.homeProducts => _ttl5Minutes,
      CacheKey.categoriesList => _ttl24Hours,
      CacheKey.categoriesStrip => const Duration(seconds: 15),
      CacheKey.productsByCategory => _ttl30Minutes,
      CacheKey.productDetails => _ttl24Hours,
    };
  }

  /// Namespace of every localized catalog entry. Bump it to quarantine all
  /// entries written by an older layout without touching other stored data.
  static const String schemaVersion = 'v3';
  static const String namespace = 'catalog:$schemaVersion';

  /// Cache key for [key] in an explicit [language] (`ar` or `en`), e.g.
  /// `catalog:v3:en:productDetails:id_41445`.
  static String key(CacheKey key, {required String language, String? suffix}) {
    final lang = ContentLanguage.normalize(language);
    final base = '$namespace:$lang:${key.name}';
    if (suffix == null || suffix.trim().isEmpty) {
      return base;
    }
    return '$base:${suffix.trim()}';
  }

  /// The same entry in every language, for invalidation.
  static List<String> keysForAllLanguages(CacheKey key, {String? suffix}) =>
      <String>[
        for (final language in ContentLanguage.supported)
          CachePolicy.key(key, language: language, suffix: suffix),
      ];

  /// Language segment of a namespaced key, or null for a legacy/other key.
  static String? languageOfKey(String key) {
    final prefix = '$namespace:';
    if (!key.startsWith(prefix)) {
      return null;
    }
    final rest = key.substring(prefix.length);
    final end = rest.indexOf(':');
    final lang = end < 0 ? rest : rest.substring(0, end);
    return ContentLanguage.supported.contains(lang) ? lang : null;
  }

  static bool isFresh(CacheKey key, DateTime savedAt) {
    return DateTime.now().difference(savedAt) <= ttl(key);
  }
}
