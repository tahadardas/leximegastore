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

  static String key(CacheKey key, {String? suffix}) {
    final base = key.name;
    final language = ContentLanguage.cacheSuffix;
    if (suffix == null || suffix.trim().isEmpty) {
      return '$base$language';
    }
    return '$base:${suffix.trim()}$language';
  }

  static bool isFresh(CacheKey key, DateTime savedAt) {
    return DateTime.now().difference(savedAt) <= ttl(key);
  }
}
