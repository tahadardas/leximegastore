import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appLocaleProvider = NotifierProvider<AppLocaleController, Locale>(
  AppLocaleController.new,
);

class AppLocaleController extends Notifier<Locale> {
  static const String _preferenceKey = 'app_locale_v1';
  static const Set<String> _supportedLanguageCodes = <String>{'ar', 'en'};

  /// Latest selected locale, readable from code that has no BuildContext
  /// (services, error mappers, alerts).
  static Locale current = const Locale('ar');

  int _revision = 0;

  @override
  Locale build() {
    unawaited(_restorePersistedLocale());
    return const Locale('ar');
  }

  Future<void> setLanguageCode(String languageCode) async {
    final normalized = languageCode.trim().toLowerCase();
    if (!_supportedLanguageCodes.contains(normalized)) {
      throw ArgumentError.value(languageCode, 'languageCode');
    }

    _revision++;
    state = Locale(normalized);
    current = state;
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
    state = Locale(stored);
    current = state;
  }
}
