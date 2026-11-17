import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_locale_controller.dart';
import '../../design_system/lexi_tokens.dart';
import '../../l10n/l10n.dart';

/// Compact pill that switches the app between Arabic and English.
///
/// It shows the language the user will switch *to* ("EN" while the app is in
/// Arabic, "عربي" while it is in English). The choice is persisted by
/// [AppLocaleController].
class LanguageToggleButton extends ConsumerWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(appLocaleProvider).languageCode;
    final isArabic = current == 'ar';
    final target = isArabic ? 'en' : 'ar';
    final label = isArabic ? 'EN' : 'عربي';
    final tooltip = isArabic
        ? context.l10n.languageEnglish
        : context.l10n.languageArabic;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: InkWell(
          borderRadius: BorderRadius.circular(LexiRadius.full),
          onTap: () =>
              ref.read(appLocaleProvider.notifier).setLanguageCode(target),
          child: Container(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: LexiColors.white,
              borderRadius: BorderRadius.circular(LexiRadius.full),
              border: Border.all(color: LexiColors.neutral200),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.language,
                  size: 16,
                  color: LexiColors.brandBlack,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: LexiColors.brandBlack,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
