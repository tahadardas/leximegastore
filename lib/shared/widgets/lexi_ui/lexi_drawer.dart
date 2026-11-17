import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_session_controller.dart';
import '../../../core/session/app_session.dart';
import '../../../design_system/lexi_tokens.dart';
import '../../../design_system/lexi_typography.dart';
import '../../../l10n/l10n.dart';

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
      backgroundColor: LexiColors.brandWhite,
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
            const Divider(height: LexiSpacing.lg, color: LexiColors.neutral200),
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
      decoration: const BoxDecoration(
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
      leading: Icon(icon, color: LexiColors.brandBlack, size: 18),
      title: Text(
        title,
        style: LexiTypography.bodyMd,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: LexiTypography.bodySm),
      trailing: const Icon(
        Icons.arrow_back_ios_new,
        size: 14,
        color: LexiColors.neutral400,
      ),
    );
  }
}
