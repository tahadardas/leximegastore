import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/localization/app_locale_controller.dart';
import 'package:lexi_mega_store/core/theme/theme_mode_controller.dart';
import 'package:lexi_mega_store/design_system/lexi_tokens.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    LexiColors.isDark = false;
    AppLocaleController.current = const Locale('ar');
  });
  tearDown(() {
    LexiColors.isDark = false;
    AppLocaleController.current = const Locale('ar');
  });

  test('the four theme x language combinations are independent', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    c.listen(darkModeProvider, (_, _) {});

    for (final dark in [false, true]) {
      for (final lang in ['ar', 'en']) {
        if (c.read(darkModeProvider) != dark) {
          await c.read(darkModeProvider.notifier).toggle();
        }
        await c.read(appLocaleProvider.notifier).setLanguageCode(lang);
        expect(c.read(darkModeProvider), dark, reason: '$dark/$lang theme');
        expect(LexiColors.isDark, dark);
        expect(AppLocaleController.current.languageCode, lang);
      }
    }
  });

  test('the chosen theme is stored and survives a language change', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    c.listen(darkModeProvider, (_, _) {});
    await c.read(darkModeProvider.notifier).toggle();
    await c.read(appLocaleProvider.notifier).setLanguageCode('en');
    await c.read(appLocaleProvider.notifier).setLanguageCode('ar');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('app_dark_mode_v1'), isTrue);
    expect(c.read(darkModeProvider), isTrue);
  });
}
