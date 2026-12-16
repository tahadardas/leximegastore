import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_locale_controller.dart';

/// The language one localized operation runs in, captured before it starts.
///
/// Anything that awaits (a request, a cache read, a cache write, a background
/// refresh) takes its language from this value and never from
/// [AppLocaleController.current], which can change while the operation is in
/// flight. [generation] grows on every real language change, so an answer from
/// an earlier generation is recognised even when the language is the same
/// again (ar -> en -> ar).
@immutable
class ContentRequestContext {
  const ContentRequestContext({
    required this.languageCode,
    required this.generation,
  });

  /// `ar` or `en`. Both are explicit; Arabic is never an empty value.
  final String languageCode;
  final int generation;

  bool get isEnglish => languageCode == 'en';

  /// True while no newer language change has happened.
  bool get isCurrent => ContentLanguage.isCurrent(this);

  @override
  bool operator ==(Object other) =>
      other is ContentRequestContext &&
      other.languageCode == languageCode &&
      other.generation == generation;

  @override
  int get hashCode => Object.hash(languageCode, generation);

  @override
  String toString() => 'ContentRequestContext($languageCode#$generation)';
}

/// Language of server content, for request parameters and cache keys.
abstract final class ContentLanguage {
  static const Set<String> supported = <String>{'ar', 'en'};

  static int _generation = 0;

  static int get generation => _generation;

  /// Called by the locale controller when the language really changes.
  static void markLanguageChanged() => _generation++;

  static String normalize(String? code) {
    final value = (code ?? '').trim().toLowerCase();
    return supported.contains(value) ? value : 'ar';
  }

  /// Snapshot of the language and generation to use for a whole operation.
  static ContentRequestContext capture() => ContentRequestContext(
    languageCode: normalize(AppLocaleController.current.languageCode),
    generation: _generation,
  );

  static bool isCurrent(ContentRequestContext context) =>
      context.generation == _generation;

  /// Legacy synchronous helper for UI code that has no operation to protect.
  static bool get isEnglish => AppLocaleController.current.languageCode == 'en';

  static bool isLocalized(String path) => _localizedRoutes.hasMatch(path);

  /// Query parameters to add to a GET for [path]. `lang` is always explicit,
  /// for Arabic as well as English.
  static Map<String, dynamic> queryFor(
    String path, {
    required ContentRequestContext context,
  }) {
    if (!isLocalized(path)) {
      return const <String, dynamic>{};
    }
    return <String, dynamic>{'lang': context.languageCode};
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
