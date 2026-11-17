import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import 'package:lexi_mega_store/design_system/lexi_tokens.dart';
import 'package:lexi_mega_store/design_system/lexi_typography.dart';

class LexiAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final bool showLogo;
  final bool showBottomAccent;
  final Color? backgroundColor;

  const LexiAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = false,
    this.showLogo = true,
    this.showBottomAccent = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final canPop = router.canPop() || navigator.canPop();
    final hasDrawer = Scaffold.maybeOf(context)?.hasDrawer ?? false;

    Widget? resolvedLeading = leading;
    if (resolvedLeading == null && !canPop && showLogo && !hasDrawer) {
      // Opened from a link or notification: there is no previous page, so give
      // a clear way to reach the home screen (the wide logo was squashed into
      // the narrow leading slot).
      resolvedLeading = IconButton(
        onPressed: () => GoRouter.of(context).go('/'),
        icon: const Icon(
          Icons.home_rounded,
          size: LexiIconSizes.sm,
          color: LexiColors.brandBlack,
        ),
        constraints: const BoxConstraints(
          minWidth: LexiTouchTargets.min,
          minHeight: LexiTouchTargets.min,
        ),
      );
    }
    if (resolvedLeading == null && canPop) {
      resolvedLeading = IconButton(
        onPressed: () {
          if (router.canPop()) {
            router.pop();
            return;
          }
          navigator.maybePop();
        },
        icon: Icon(
          // Points toward the "back" side in both RTL (right) and LTR (left).
          Directionality.of(context) == TextDirection.rtl
              ? Icons.chevron_right
              : Icons.chevron_left,
          size: LexiIconSizes.sm,
          color: LexiColors.brandBlack,
        ),
        constraints: const BoxConstraints(
          minWidth: LexiTouchTargets.min,
          minHeight: LexiTouchTargets.min,
        ),
      );
    }

    return AppBar(
      toolbarHeight: 64,
      backgroundColor: backgroundColor ?? LexiColors.brandWhite,
      foregroundColor: LexiColors.brandBlack,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      leading: resolvedLeading,
      iconTheme: const IconThemeData(color: LexiColors.brandBlack),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: LexiTypography.h3.copyWith(
          color: LexiColors.brandBlack,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: actions,
      bottom: showBottomAccent
          ? PreferredSize(
              preferredSize: const Size.fromHeight(2),
              child: Container(
                height: 2,
                width: double.infinity,
                color: LexiColors.neutral200,
              ),
            )
          : null,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(showBottomAccent ? 66 : 64);
}
