import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_session_controller.dart';
import '../../../core/session/app_session.dart';
import '../../../design_system/lexi_tokens.dart';
import '../../../design_system/lexi_typography.dart';
import '../../../l10n/l10n.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/theme_mode_controller.dart';

class LexiDrawer extends ConsumerWidget {
  const LexiDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final userLabel = session.displayName;
    final canAccessDashboard = session.isAdmin;
    final canAccessCourierDashboard = session.isDeliveryAgent;
    final isLoggedIn = session.isLoggedIn;

    return Drawer(
      backgroundColor: LexiColors.surface,
      child: SafeArea(
        bottom: true,
        child: ListView(
          padding: const EdgeInsetsDirectional.only(bottom: LexiSpacing.md),
          children: [
            _DrawerHeader(userLabel: userLabel),
            if (session.isLoading)
              const SizedBox(
                height: 2,
                child: LinearProgressIndicator(color: LexiColors.brandPrimary),
              ),
            const _DrawerPreferences(),
            _DrawerItem(
              icon: Icons.home,
              title: context.l10n.homeTitle,
              onTap: () => _go(context, '/'),
            ),
            _DrawerItem(
              icon: Icons.category,
              title: context.l10n.homeCategoriesTooltip,
              onTap: () => _go(context, '/categories'),
            ),
            _DrawerItem(
              icon: Icons.flash_on,
              title: context.l10n.navDeals,
              onTap: () => _go(context, '/deals'),
            ),
            _DrawerItem(
              icon: Icons.shopping_cart,
              title: context.l10n.navCart,
              onTap: () => _go(context, '/cart'),
            ),
            _DrawerItem(
              icon: Icons.history,
              title: context.l10n.drawerIncompletePayments,
              onTap: () => _go(context, '/orders/incomplete-shamcash'),
            ),
            if (isLoggedIn)
              _DrawerItem(
                icon: Icons.inventory,
                title: context.l10n.appMyOrdersTitle,
                onTap: () => _go(context, '/orders'),
              )
            else
              _DrawerItem(
                icon: Icons.my_location,
                title: context.l10n.drawerTrackOrder,
                onTap: () => _go(context, '/track-order'),
              ),
            if (isLoggedIn)
              _DrawerItem(
                icon: Icons.person,
                title: context.l10n.appProfileTitle,
                onTap: () => _go(context, '/profile'),
              )
            else
              _DrawerItem(
                icon: Icons.login,
                title: context.l10n.drawerLogin,
                onTap: () => _go(context, '/login'),
              ),
            _DrawerItem(
              icon: Icons.favorite,
              title: context.l10n.appWishlistTitle,
              onTap: () => _go(context, '/wishlist'),
            ),
            _DrawerItem(
              icon: Icons.security,
              title: context.l10n.drawerLegal,
              onTap: () => _go(context, '/legal'),
            ),
            Divider(height: LexiSpacing.lg, color: LexiColors.neutral200),
            if (canAccessDashboard)
              _DrawerItem(
                icon: Icons.dashboard_outlined,
                title: context.l10n.drawerAdminDashboard,
                subtitle: context.l10n.drawerAdminAccess,
                onTap: () => _go(context, '/admin/dashboard'),
              ),
            if (canAccessCourierDashboard)
              _DrawerItem(
                icon: Icons.local_shipping,
                title: context.l10n.drawerCourierDashboard,
                subtitle: context.l10n.drawerCourierSubtitle,
                onTap: () => _go(context, '/delivery/dashboard'),
              ),
            if (isLoggedIn)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  LexiSpacing.md,
                  LexiSpacing.sm,
                  LexiSpacing.md,
                  LexiSpacing.md,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(authSessionControllerProvider).logout();
                      if (!context.mounted) return;
                      _go(context, '/profile');
                    },
                    icon: const Icon(Icons.logout_outlined),
                    label: Text(context.l10n.drawerLogout),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, String path) {
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go(path);
    });
  }
}

class _DrawerHeader extends StatelessWidget {
  final String? userLabel;

  const _DrawerHeader({required this.userLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(LexiSpacing.md),
      decoration: BoxDecoration(
        color: LexiColors.brandBlack,
        border: Border(
          bottom: BorderSide(color: LexiColors.brandPrimary, width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(LexiRadius.sm),
            child: Image.asset(
              'assets/images/logo_long.jpg',
              height: 52,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: LexiSpacing.sm),
          Text(
            userLabel == null
                ? context.l10n.drawerGuestWelcome
                : context.l10n.drawerUserWelcome(userLabel!),
            style: LexiTypography.bodySm.copyWith(color: LexiColors.brandWhite),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: LexiColors.textPrimary, size: 18),
      title: Text(
        title,
        style: LexiTypography.bodyMd,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: LexiTypography.bodySm),
      trailing: Icon(
        Icons.arrow_back_ios_new,
        size: 14,
        color: LexiColors.neutral400,
      ),
    );
  }
}

/// Language and theme choices, kept together above the menu entries.
class _DrawerPreferences extends ConsumerWidget {
  const _DrawerPreferences();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(appLocaleProvider).languageCode;
    final dark = ref.watch(darkModeProvider);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        LexiSpacing.md,
        LexiSpacing.sm,
        LexiSpacing.md,
        LexiSpacing.sm,
      ),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: LexiColors.neutral100,
          borderRadius: BorderRadius.circular(LexiRadius.lg),
          border: Border.all(color: LexiColors.neutral200),
        ),
        child: Column(
          children: [
            _Segments(
              icon: Icons.language,
              segments: [
                _Segment(
                  label: l10n.languageArabic,
                  selected: language == 'ar',
                  onTap: () => ref
                      .read(appLocaleProvider.notifier)
                      .setLanguageCode('ar'),
                ),
                _Segment(
                  label: l10n.languageEnglish,
                  selected: language == 'en',
                  onTap: () => ref
                      .read(appLocaleProvider.notifier)
                      .setLanguageCode('en'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _Segments(
              icon: dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              segments: [
                _Segment(
                  label: l10n.switchToLightMode,
                  icon: Icons.light_mode_rounded,
                  selected: !dark,
                  onTap: () {
                    if (dark) {
                      ref.read(darkModeProvider.notifier).toggle();
                    }
                  },
                ),
                _Segment(
                  label: l10n.switchToDarkMode,
                  icon: Icons.dark_mode_rounded,
                  selected: dark,
                  onTap: () {
                    if (!dark) {
                      ref.read(darkModeProvider.notifier).toggle();
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Segment {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });
}

class _Segments extends StatelessWidget {
  final IconData icon;
  final List<_Segment> segments;

  const _Segments({required this.icon, required this.segments});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, end: 4),
          child: Icon(icon, size: 20, color: LexiColors.textSecondary),
        ),
        for (final segment in segments)
          Expanded(
            child: Semantics(
              button: true,
              selected: segment.selected,
              label: segment.label,
              child: InkWell(
                borderRadius: BorderRadius.circular(LexiRadius.md),
                onTap: segment.onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: segment.selected
                        ? LexiColors.brandPrimary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(LexiRadius.md),
                  ),
                  child: Text(
                    segment.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: segment.selected
                          ? LexiColors.brandBlack
                          : LexiColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
