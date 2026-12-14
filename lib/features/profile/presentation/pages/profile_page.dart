import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/auth/auth_session_controller.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/security/app_lock_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/session/app_session.dart';
import '../../../../core/images/image_url_optimizer.dart';
import '../../../../core/localization/app_locale_controller.dart';
import '../../../../design_system/lexi_icons.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../../../../shared/widgets/lexi_ui/lexi_card.dart';
import '../../../../shared/widgets/lexi_ui/lexi_drawer.dart';
import '../../../../shared/widgets/loading_body_stack.dart';
import '../../../../ui/widgets/lexi_safe_bottom.dart';
import '../../../auth/domain/entities/customer_user.dart';
import '../../../auth/presentation/controllers/customer_auth_controller.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final authState = ref.watch(customerAuthControllerProvider);
    final customer = authState.asData?.value;
    final session = ref.watch(appSessionProvider);
    final isLoggedIn = session.isLoggedIn;

    final quickActions = <_QuickActionData>[
      _QuickActionData(
        icon: LexiIcons.wishlist,
        label: context.l10n.commonFavorites,
        onTap: () => context.push('/wishlist'),
      ),
      _QuickActionData(
        icon: LexiIcons.notifications,
        label: context.l10n.profileNotifications,
        onTap: () => context.push('/notifications'),
      ),
      if (isLoggedIn)
        _QuickActionData(
          icon: LexiIcons.orders,
          label: context.l10n.profileMyOrders,
          onTap: () => context.push('/orders'),
        )
      else
        _QuickActionData(
          icon: LexiIcons.package,
          label: context.l10n.profileTrackOrder,
          onTap: () => context.push('/track-order'),
        ),
      _QuickActionData(
        icon: LexiIcons.support,
        label: context.l10n.profileSupport,
        onTap: () => context.push('/support/tickets'),
      ),
    ];

    final actions = <_ActionData>[
      if (isLoggedIn)
        _ActionData(
          icon: Icons.manage_accounts_outlined,
          title: context.l10n.profileUpdateData,
          subtitle: context.l10n.profileUpdateDataSubtitle,
          onTap: () => context.push('/profile/update'),
        ),
      if (isLoggedIn)
        _ActionData(
          icon: Icons.delete_outline,
          title: context.l10n.profileDeleteAccount,
          subtitle: context.l10n.profileDeleteAccountSubtitle,
          onTap: () => _startDeleteAccountFlow(context, ref),
        ),
      if (!isLoggedIn)
        _ActionData(
          icon: Icons.login,
          title: context.l10n.commonSignIn,
          subtitle: context.l10n.profileSignInSubtitle,
          onTap: () => context.push('/login'),
        ),
      if (!isLoggedIn)
        _ActionData(
          icon: Icons.person_add_outlined,
          title: context.l10n.authCreateAccount,
          subtitle: context.l10n.profileRegisterSubtitle,
          onTap: () => context.push('/register'),
        ),
      if (isLoggedIn)
        _ActionData(
          icon: Icons.logout,
          title: context.l10n.profileSignOut,
          subtitle: context.l10n.profileSignOutSubtitle,
          onTap: () async {
            await ref.read(authSessionControllerProvider).logout();
            if (!context.mounted) {
              return;
            }
            ScaffoldMessenger.of(context).showSnackBar(
              lexiFloatingSnackBar(
                context,
                content: Text(context.l10n.profileSignedOut),
              ),
            );
          },
        ),
    ];

    return Scaffold(
      drawer: const LexiDrawer(),
      appBar: LexiAppBar(title: l10n.appProfileTitle),
      body: LoadingBodyStack(
        isLoading: authState.isLoading,
        blockTouches: false,
        overlayColor: Colors.transparent,
        child: ListView(
          padding: const EdgeInsets.all(LexiSpacing.s16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _ProfileHeader(
              isLoggedIn: isLoggedIn,
              displayName: customer?.fullName ?? session.displayName,
              subTitle: (customer?.email ?? session.email ?? '').trim().isEmpty
                  ? (customer?.phone ?? session.phone ?? '')
                  : (customer?.email ?? session.email),
              avatarUrl: customer?.avatarUrl ?? '',
              onOpenSupport: () => context.push('/support/tickets'),
            ),
            const SizedBox(height: LexiSpacing.s12),
            _QuickActions(items: quickActions),
            if (customer != null) ...[
              const SizedBox(height: LexiSpacing.s12),
              _AccountSummaryCard(customer: customer),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: LexiSpacing.s24),
              Text(l10n.profileActionsTitle, style: LexiTypography.h3),
              const SizedBox(height: LexiSpacing.s8),
              for (final item in actions)
                _ProfileActionTile(
                  icon: item.icon,
                  title: item.title,
                  subtitle: item.subtitle,
                  onTap: item.onTap,
                ),
            ],
            const SizedBox(height: LexiSpacing.s24),
            Text(l10n.profileSettingsTitle, style: LexiTypography.h3),
            const SizedBox(height: LexiSpacing.s8),
            _SettingsCard(
              onLanguageTap: () async {
                final selectedLanguage = await showDialog<String>(
                  context: context,
                  builder: (dialogContext) {
                    final currentLanguage = ref
                        .read(appLocaleProvider)
                        .languageCode;
                    return SimpleDialog(
                      title: Text(dialogContext.l10n.languageChoose),
                      children: [
                        SimpleDialogOption(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop('ar'),
                          child: _LanguageChoice(
                            label: dialogContext.l10n.languageArabic,
                            selected: currentLanguage == 'ar',
                          ),
                        ),
                        SimpleDialogOption(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop('en'),
                          child: _LanguageChoice(
                            label: dialogContext.l10n.languageEnglish,
                            selected: currentLanguage == 'en',
                          ),
                        ),
                      ],
                    );
                  },
                );
                if (selectedLanguage != null) {
                  await ref
                      .read(appLocaleProvider.notifier)
                      .setLanguageCode(selectedLanguage);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startDeleteAccountFlow(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.profileDeleteAccount),
        content: Text(context.l10n.profileDeleteWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: LexiColors.error),
            child: Text(context.l10n.commonContinue),
          ),
        ],
      ),
    );

    if (shouldContinue != true || !context.mounted) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _DeleteAccountConfirmDialog(),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await ref.read(authSessionControllerProvider).deleteAccount();
      await ref.read(customerAuthControllerProvider.notifier).handleLogout();
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        lexiFloatingSnackBar(
          context,
          content: Text(context.l10n.profileAccountDeleted),
        ),
      );
      context.go(AppRoutePaths.home);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        lexiFloatingSnackBar(
          context,
          content: Text(_deleteAccountErrorMessage(context, error)),
        ),
      );
    }
  }

  String _deleteAccountErrorMessage(BuildContext context, Object error) {
    if (error is AccountDeletionUnavailableException) {
      return error.message;
    }
    if (error is AppFailure) {
      return error.message;
    }
    return context.l10n.profileDeleteFailed;
  }
}

class _DeleteAccountConfirmDialog extends StatefulWidget {
  const _DeleteAccountConfirmDialog();

  @override
  State<_DeleteAccountConfirmDialog> createState() =>
      _DeleteAccountConfirmDialogState();
}

class _DeleteAccountConfirmDialogState
    extends State<_DeleteAccountConfirmDialog> {
  final TextEditingController _controller = TextEditingController();

  bool get _canConfirm =>
      _controller.text.trim() == context.l10n.commonDeleteWord;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.profileDeleteConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.toConfirmTypeTheWordAnd),
          const SizedBox(height: LexiSpacing.s12),
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: context.l10n.type,
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _canConfirm ? () => Navigator.of(context).pop(true) : null,
          style: FilledButton.styleFrom(backgroundColor: LexiColors.error),
          child: Text(context.l10n.profileDeleteAccount),
        ),
      ],
    );
  }
}

class _ActionData {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

class _LanguageChoice extends StatelessWidget {
  final String label;
  final bool selected;

  const _LanguageChoice({required this.label, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: LexiTypography.bodyMd)),
        if (selected)
          const Icon(Icons.check_rounded, color: LexiColors.brandPrimary),
      ],
    );
  }
}

class _QuickActionData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionData({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

class _QuickActions extends StatelessWidget {
  final List<_QuickActionData> items;

  const _QuickActions({required this.items});

  @override
  Widget build(BuildContext context) {
    return LexiCard(
      padding: const EdgeInsets.all(LexiSpacing.s8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth >= 520 ? 4 : 2;
          final ratio = crossAxisCount == 4 ? 1.1 : 2.1;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: LexiSpacing.s8,
              mainAxisSpacing: LexiSpacing.s8,
              childAspectRatio: ratio,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(LexiRadius.sm),
                child: Container(
                  decoration: BoxDecoration(
                    color: LexiColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(LexiRadius.sm),
                    border: Border.all(color: LexiColors.borderSubtle),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: LexiSpacing.s8,
                    vertical: LexiSpacing.s8,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.icon,
                        color: LexiColors.brandPrimary,
                        size: LexiIcons.secondarySize,
                      ),
                      const SizedBox(height: LexiSpacing.s4),
                      Text(
                        item.label,
                        style: LexiTypography.bodySm,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final bool isLoggedIn;
  final String? displayName;
  final String? subTitle;
  final String avatarUrl;
  final VoidCallback onOpenSupport;

  const _ProfileHeader({
    required this.isLoggedIn,
    required this.displayName,
    required this.subTitle,
    required this.avatarUrl,
    required this.onOpenSupport,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedAvatarUrl = avatarUrl.trim().isEmpty
        ? ''
        : ImageUrlOptimizer.optimize(avatarUrl.trim(), preferWebp: false);
    final ImageProvider avatarProvider = normalizedAvatarUrl.isEmpty
        ? const AssetImage('assets/images/logo_square.jpg')
        : NetworkImage(normalizedAvatarUrl);

    return LexiCard(
      padding: EdgeInsets.zero,
      color: LexiColors.brandBlack,
      child: Padding(
        padding: const EdgeInsets.all(LexiSpacing.s16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: LexiColors.brandWhite.withValues(alpha: 0.2),
              backgroundImage: avatarProvider,
              onBackgroundImageError: (_, _) {},
            ),
            const SizedBox(width: LexiSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    !isLoggedIn
                        ? context.l10n.loginWelcomeTitle
                        : context.l10n.welcome(
                            displayName?.trim().isNotEmpty == true
                                ? displayName!
                                : context.l10n.guestCustomerName,
                          ),
                    style: LexiTypography.labelLg.copyWith(
                      color: LexiColors.brandWhite,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: LexiSpacing.s4),
                  Text(
                    !isLoggedIn
                        ? context.l10n.signInToSaveYourDetails
                        : (subTitle?.trim().isNotEmpty == true
                              ? subTitle!.trim()
                              : context.l10n.youCanManageYourOrdersAnd),
                    style: LexiTypography.bodySm.copyWith(
                      color: LexiColors.brandWhite.withValues(alpha: 0.86),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: context.l10n.profileSupportTooltip,
              onPressed: onOpenSupport,
              icon: const Icon(
                LexiIcons.support,
                size: LexiIcons.secondarySize,
              ),
              color: LexiColors.brandPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountSummaryCard extends StatelessWidget {
  final CustomerUser customer;

  const _AccountSummaryCard({required this.customer});

  @override
  Widget build(BuildContext context) {
    return LexiCard(
      padding: const EdgeInsets.all(LexiSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.profileAccountData, style: LexiTypography.labelLg),
          const SizedBox(height: LexiSpacing.s8),
          _DataLine(label: context.l10n.profileName, value: customer.fullName),
          _DataLine(label: context.l10n.profileEmail, value: customer.email),
          _DataLine(
            label: context.l10n.profilePhone,
            value: customer.phone.trim().isEmpty
                ? context.l10n.profileNotAdded
                : customer.phone,
          ),
          _DataLine(
            label: context.l10n.authAddress,
            value: customer.address1.trim().isEmpty
                ? context.l10n.profileNotAdded
                : customer.address1,
          ),
        ],
      ),
    );
  }
}

class _DataLine extends StatelessWidget {
  final String label;
  final String value;

  const _DataLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: LexiSpacing.s8),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: LexiTypography.bodySm.copyWith(
                color: LexiColors.textMuted,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: LexiSpacing.s8),
          Expanded(
            child: Text(
              value,
              style: LexiTypography.bodyMd,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends ConsumerWidget {
  final VoidCallback onLanguageTap;

  const _SettingsCard({required this.onLanguageTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final locale = ref.watch(appLocaleProvider);
    final isLoggedIn = session.isLoggedIn;

    return LexiCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.security, color: LexiColors.neutral600),
            title: Text(
              context.l10n.profileSecurity,
              style: LexiTypography.labelLg,
            ),
          ),
          _buildAppLockTile(context, ref, isLoggedIn),
          const Divider(height: 1, color: LexiColors.neutral200),
          ListTile(
            onTap: onLanguageTap,
            leading: const Icon(Icons.language, color: LexiColors.neutral600),
            title: Text(
              context.l10n.languageTitle,
              style: LexiTypography.bodyMd,
            ),
            subtitle: Text(
              locale.languageCode == 'en'
                  ? context.l10n.languageEnglish
                  : context.l10n.languageArabic,
              style: LexiTypography.bodySm,
            ),
            trailing: const Icon(
              Icons.arrow_back_ios_new,
              size: 16,
              color: LexiColors.neutral400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppLockTile(
    BuildContext context,
    WidgetRef ref,
    bool isLoggedIn,
  ) {
    final lockService = ref.watch(appLockServiceProvider);
    final lockEnabled = lockService.lockEnabled;
    final statusText = !isLoggedIn
        ? context.l10n.profileSignInFirst
        : lockEnabled
        ? context.l10n.profileLockEnabled
        : context.l10n.profileLockDisabled;

    return ListTile(
      leading: Icon(
        lockEnabled ? Icons.lock_rounded : Icons.lock_open_rounded,
        color: lockEnabled ? LexiColors.brandPrimary : LexiColors.neutral600,
      ),
      title: Text(context.l10n.profileAppLock, style: LexiTypography.bodyMd),
      subtitle: Text(statusText, style: LexiTypography.bodySm),
      trailing: const Icon(
        Icons.arrow_back_ios_new,
        size: 16,
        color: LexiColors.neutral400,
      ),
      onTap: isLoggedIn
          ? () => context.push(AppRoutePaths.securityEnable)
          : null,
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: LexiSpacing.s8),
      child: LexiCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: ListTile(
          leading: Icon(
            icon,
            color: LexiColors.brandPrimary,
            size: LexiIcons.secondarySize,
          ),
          title: Text(title, style: LexiTypography.labelLg),
          subtitle: Text(subtitle, style: LexiTypography.bodySm),
          trailing: const Icon(
            Icons.arrow_back_ios_new,
            size: 16,
            color: LexiColors.neutral400,
          ),
        ),
      ),
    );
  }
}
