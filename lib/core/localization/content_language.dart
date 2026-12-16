import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_locale_controller.dart';

/// Language of server content, for request parameters and cache keys.
///
/// Arabic is the server default, so it adds nothing: existing requests and
/// cache entries stay exactly as they were.
abstract final class ContentLanguage {
  static const String englishCacheSuffix = '@en2';

  static bool get isEnglish => AppLocaleController.current.languageCode == 'en';

  static String get cacheSuffix => isEnglish ? englishCacheSuffix : '';

  static bool isLocalized(String path) => _localizedRoutes.hasMatch(path);

  /// Query parameters to add to a GET for [path].
  static Map<String, dynamic> queryFor(String path) {
    if (!isEnglish || !isLocalized(path)) {
      return const <String, dynamic>{};
    }
    return const <String, dynamic>{'lang': 'en'};
  }

  static final RegExp _localizedRoutes = RegExp(
    r'/lexi/v1/(products|categories|brands|search|home|shipping|quick-offers|wishlist|merch|ai)(/|\?|&|$)',
  );
}

/// Watched by content data sources so a language switch rebuilds them and
/// late responses in the old language are dropped with the old instance.
final contentLanguageProvider = Provider<String>(
  (ref) => ref.watch(appLocaleProvider).languageCode,
);
