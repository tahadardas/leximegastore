import 'package:flutter/material.dart';

import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../l10n/l10n.dart';

class HomeSectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final bool showViewAll;
  final VoidCallback? onViewAll;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.subtitle = '',
    this.icon,
    this.showViewAll = false,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedTitle = title.trim();
    final normalizedSubtitle = subtitle.trim();
    if (normalizedTitle.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: LexiSpacing.s4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: LexiColors.brandPrimary.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(LexiRadius.button),
              ),
              child: Icon(icon, size: 17, color: LexiColors.brandBlack),
            ),
            const SizedBox(width: LexiSpacing.s8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  normalizedTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LexiTypography.h3.copyWith(
                    color: LexiColors.textPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (normalizedSubtitle.isNotEmpty)
                  Text(
                    normalizedSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LexiTypography.caption.copyWith(
                      color: LexiColors.neutral600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          if (showViewAll && onViewAll != null)
            TextButton.icon(
              onPressed: onViewAll,
              icon: const Icon(Icons.chevron_left, size: 16),
              iconAlignment: IconAlignment.end,
              label: Text(context.l10n.actionViewAll),
              style: TextButton.styleFrom(
                foregroundColor: LexiColors.info,
                textStyle: LexiTypography.caption.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
