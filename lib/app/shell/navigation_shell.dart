import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import 'package:go_router/go_router.dart';

import '../../core/errors/global_error_handler.dart';
import '../../design_system/lexi_icons.dart';
import '../../design_system/lexi_tokens.dart';
import '../../features/cart/presentation/controllers/cart_controller.dart';
import '../../l10n/l10n.dart';
import '../../shared/ui/lexi_alert.dart';
import '../../shared/widgets/whatsapp_fab.dart';
import '../../ui/widgets/lexi_safe_bottom.dart';
import '../router/app_routes.dart';

class NavigationShell extends ConsumerStatefulWidget {
  final Widget child;

  const NavigationShell({super.key, required this.child});

  @override
  ConsumerState<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends ConsumerState<NavigationShell> {
  String _currentPath(BuildContext context) {
    try {
      return GoRouterState.of(context).uri.path;
    } catch (_) {
      return GoRouter.of(context).routeInformationProvider.value.uri.path;
    }
  }

  int _currentIndexFromPath(String location) {
    if (location.startsWith(AppRoutePaths.categories)) return 1;
    if (location.startsWith(AppRoutePaths.deals)) return 2;
    if (location.startsWith(AppRoutePaths.cart)) return 3;
    if (location.startsWith(AppRoutePaths.profile)) return 4;
    return 0;
  }

  String _pathForIndex(int index) {
    switch (index) {
      case 0:
        return AppRoutePaths.home;
      case 1:
        return AppRoutePaths.categories;
      case 2:
        return AppRoutePaths.deals;
      case 3:
        return AppRoutePaths.cart;
      case 4:
        return AppRoutePaths.profile;
      default:
        return AppRoutePaths.home;
    }
  }

  String _routeNameForIndex(int index) {
    switch (index) {
      case 0:
        return AppRouteNames.home;
      case 1:
        return AppRouteNames.categories;
      case 2:
        return AppRouteNames.deals;
      case 3:
        return AppRouteNames.cart;
      case 4:
        return AppRouteNames.profile;
      default:
        return AppRouteNames.home;
    }
  }

  void _onTap(BuildContext context, int index) {
    final path = _pathForIndex(index);
    final currentPath = _currentPath(context);
    if (currentPath == path) {
      return;
    }
    context.goNamedSafe(_routeNameForIndex(index));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(globalErrorProvider, (previous, next) {
      if (next.message != null) {
        LexiAlert.error(context, text: next.message!);
        ref.read(globalErrorProvider.notifier).clear();
      }
    });

    final cartState = ref.watch(cartControllerProvider).valueOrNull;
    final cartCount = cartState?.totalQty ?? 0;
    final navBadges = <int, dynamic>{
      if (cartCount > 0)
        3: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: LexiColors.error,
            borderRadius: BorderRadius.circular(10),
          ),
          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
          child: Text(
            cartCount > 99 ? '99+' : '$cartCount',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              height: 1.0,
            ),
            textAlign: TextAlign.center,
          ),
        ),
    };

    final routePath = _currentPath(context);
    final selectedIndex = _currentIndexFromPath(routePath);
    final navHeight = LexiLayout.bottomNavHeight(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        final router = GoRouter.of(context);
        if (router.canPop()) {
          router.pop();
          return;
        }

        if (selectedIndex != 0 || routePath != AppRoutePaths.home) {
          context.goNamedSafe(AppRouteNames.home);
          return;
        }

        LexiAlert.confirm(
          context,
          title: context.l10n.exitConfirmTitle,
          text: context.l10n.exitConfirmBody,
          confirmText: context.l10n.commonYes,
          cancelText: context.l10n.commonNo,
          onConfirm: () {
            SystemNavigator.pop();
          },
        );
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: LexiColors.background,
        body: widget.child,
        // Not on the cart, where it would cover the checkout button.
        floatingActionButton: selectedIndex == 3 ? null : const WhatsAppFab(),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        bottomNavigationBar: LexiSafeBottom(
          keyboardAware: false,
          backgroundColor: LexiColors.surface,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: LexiColors.surface,
              boxShadow: LexiShadows.card,
              border: Border(top: BorderSide(color: LexiColors.gray200)),
            ),
            child: ConvexAppBar.badge(
              navBadges,
              initialActiveIndex: selectedIndex,
              onTap: (index) => _onTap(context, index),
              backgroundColor: LexiColors.surface,
              activeColor: LexiColors.brandPrimary,
              color: LexiColors.gray500,
              elevation: 0,
              height: navHeight,
              top: -6,
              style: TabStyle.react,
              items: [
                TabItem(icon: Icons.home, title: context.l10n.homeTitle),
                TabItem(
                  icon: LexiIcons.categories,
                  title: context.l10n.homeCategoriesTooltip,
                ),
                TabItem(icon: LexiIcons.deals, title: context.l10n.navDeals),
                TabItem(icon: LexiIcons.cart, title: context.l10n.navCart),
                TabItem(
                  icon: LexiIcons.profile,
                  title: context.l10n.appProfileTitle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
