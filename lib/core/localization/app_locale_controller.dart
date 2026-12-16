import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content_language.dart';

final appLocaleProvider = NotifierProvider<AppLocaleController, Locale>(
  AppLocaleController.new,
);

class AppLocaleController extends Notifier<Locale> {
  static const String _preferenceKey = 'app_locale_v1';
  static const Set<String> _supportedLanguageCodes = <String>{'ar', 'en'};

  /// Latest selected locale, readable from code that has no BuildContext
  /// (services, error mappers, alerts). Do not use it to build a cache key
  /// after an `await`: capture a [ContentRequestContext] before the operation.
  static Locale current = const Locale('ar');

  static bool _restoredAtStartup = false;

  int _revision = 0;

  /// Reads the stored language before the first frame so a user who chose
  /// English never triggers an Arabic request first. Local read only; it does
  /// not wait for the network.
  static Future<void> restoreBeforeStartup() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final stored = preferences
          .getString(_preferenceKey)
          ?.trim()
          .toLowerCase();
      if (stored != null && _supportedLanguageCodes.contains(stored)) {
        current = Locale(stored);
      }
    } catch (_) {
      // Keep the Arabic default if preferences cannot be read.
    } finally {
      _restoredAtStartup = true;
    }
  }

  @override
  Locale build() {
    if (!_restoredAtStartup) {
      unawaited(_restorePersistedLocale());
    }
    return current;
  }

  Future<void> setLanguageCode(String languageCode) async {
    final normalized = languageCode.trim().toLowerCase();
    if (!_supportedLanguageCodes.contains(normalized)) {
      throw ArgumentError.value(languageCode, 'languageCode');
    }

    _revision++;
    _apply(Locale(normalized));
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_preferenceKey, normalized);
  }

  Future<void> _restorePersistedLocale() async {
    final revisionAtStart = _revision;
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_preferenceKey)?.trim().toLowerCase();
    if (revisionAtStart != _revision ||
        stored == null ||
        !_supportedLanguageCodes.contains(stored)) {
      return;
    }
    _apply(Locale(stored));
  }

  void _apply(Locale locale) {
    final changed = locale.languageCode != current.languageCode;
    state = locale;
    current = locale;
    if (changed) {
      ContentLanguage.markLanguageChanged();
    }
  }
}
