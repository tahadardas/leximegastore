import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/localization/app_locale_controller.dart';
import 'package:lexi_mega_store/core/theme/theme_mode_controller.dart';
import 'package:lexi_mega_store/design_system/lexi_tokens.dart';
import 'package:lexi_mega_store/core/session/app_session.dart';
import 'package:lexi_mega_store/l10n/app_localizations.dart';
import 'package:lexi_mega_store/shared/widgets/lexi_ui/lexi_drawer.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Session extends ChangeNotifier implements AppSession {
  @override
  String? get displayName => null;
  @override
  bool get isAdmin => false;
  @override
  bool get isDeliveryAgent => false;
  @override
  bool get isLoggedIn => false;
  @override
  bool get isLoading => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('drawer switches language and theme above the menu', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    LexiColors.isDark = false;
    AppLocaleController.current = const Locale('ar');
    final container = ProviderContainer(
      overrides: [appSessionProvider.overrideWith((ref) => _Session())],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: LexiDrawer()),
        ),
      ),
    );
    await tester.pump();

    final english = find.text('English');
    final dark = find.text('Dark mode');
    expect(english, findsOneWidget);
    expect(dark, findsOneWidget);
    // The controls sit above the first menu entry.
    expect(
      tester.getTopLeft(english).dy,
      lessThan(tester.getTopLeft(find.byIcon(Icons.home)).dy),
    );

    await tester.tap(english);
    await tester.pump(const Duration(milliseconds: 50));
    expect(container.read(appLocaleProvider).languageCode, 'en');

    await tester.tap(dark);
    await tester.pump(const Duration(milliseconds: 50));
    expect(container.read(darkModeProvider), isTrue);
    LexiColors.isDark = false;
  });
}
