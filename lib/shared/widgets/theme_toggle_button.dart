import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme_mode_controller.dart';
import '../../design_system/lexi_tokens.dart';
import '../../l10n/l10n.dart';

/// Moon in the light theme, sun in the dark one.
class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(darkModeProvider);
    return IconButton(
      tooltip: dark
          ? context.l10n.switchToLightMode
          : context.l10n.switchToDarkMode,
      visualDensity: VisualDensity.compact,
      onPressed: () => unawaited(ref.read(darkModeProvider.notifier).toggle()),
      icon: Icon(
        dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
        color: dark ? LexiColors.brandPrimary : LexiColors.brandBlack,
      ),
    );
  }
}
