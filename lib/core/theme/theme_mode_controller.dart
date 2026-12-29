import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../design_system/lexi_tokens.dart';

/// True when the dark theme is on. Change it with [ThemeModeController.toggle].
final darkModeProvider = NotifierProvider<ThemeModeController, bool>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<bool> {
  static const String _preferenceKey = 'app_dark_mode_v1';

  bool _chosen = false;

  @override
  bool build() {
    unawaited(_restore());
    return LexiColors.isDark;
  }

  Future<void> toggle() async {
    _chosen = true;
    _apply(!state);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_preferenceKey, state);
  }

  Future<void> _restore() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getBool(_preferenceKey);
    if (stored != null && !_chosen && stored != state) {
      _apply(stored);
    }
  }

  void _apply(bool dark) {
    LexiColors.isDark = dark;
    state = dark;
    // The colors are read from LexiColors rather than from the theme, so
    // every mounted widget, including const ones, has to build again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      void rebuild(Element element) {
        element.markNeedsBuild();
        element.visitChildren(rebuild);
      }

      WidgetsBinding.instance.rootElement?.visitChildren(rebuild);
    });
    WidgetsBinding.instance.scheduleFrame();
  }
}
