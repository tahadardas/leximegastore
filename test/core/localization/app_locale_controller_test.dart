import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/localization/app_locale_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to Arabic and persists an English selection', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(appLocaleProvider).languageCode, 'ar');

    await container.read(appLocaleProvider.notifier).setLanguageCode('en');

    expect(container.read(appLocaleProvider).languageCode, 'en');
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('app_locale_v1'), 'en');
  });
}
