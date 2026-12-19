import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/theme/theme_mode_controller.dart';
import 'package:lexi_mega_store/design_system/lexi_tokens.dart';
import 'package:lexi_mega_store/shared/widgets/lexi_home_logo.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _asset(WidgetTester tester) {
  final image = tester.widget<Image>(find.byType(Image));
  return ((image.image) as AssetImage).assetName;
}

void main() {
  testWidgets('logo follows the theme', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    LexiColors.isDark = false;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: LexiHomeLogo())),
      ),
    );
    expect(_asset(tester), LexiHomeLogo.lightAsset);

    await container.read(darkModeProvider.notifier).toggle();
    await tester.pump();
    expect(_asset(tester), LexiHomeLogo.darkAsset);
    LexiColors.isDark = false;
  });
}
