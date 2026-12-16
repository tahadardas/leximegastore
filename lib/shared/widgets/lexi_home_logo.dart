import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme_mode_controller.dart';

/// Store logo for the home header. The dark-lettered version is used on the
/// light theme and the light-lettered one on the dark theme.
class LexiHomeLogo extends ConsumerWidget {
  final double height;

  const LexiHomeLogo({super.key, this.height = 56});

  static const String lightAsset = 'assets/images/logo_home_light.png';
  static const String darkAsset = 'assets/images/logo_home_dark.png';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(darkModeProvider);
    return Image.asset(
      dark ? darkAsset : lightAsset,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'Lexi Mega Store',
    );
  }
}
