import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../../../../shared/widgets/lexi_ui/lexi_card.dart';
import '../../../../l10n/l10n.dart';

class LegalHubPage extends StatelessWidget {
  const LegalHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexiColors.neutral50,
      appBar: LexiAppBar(title: context.l10n.legalHubTitle),
      body: ListView(
        padding: const EdgeInsets.all(LexiSpacing.s16),
        children: [
          Text(
            context.l10n.legalHubIntro,
            style: LexiTypography.bodyLg.copyWith(
              color: LexiColors.textSecondary,
            ),
          ),
          const SizedBox(height: LexiSpacing.s12),
          LexiCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _LegalTile(
                  icon: Icons.security,
                  title: context.l10n.legalPrivacyPolicy,
                  subtitle: context.l10n.legalPrivacySubtitle,
                  onTap: () => context.push(AppRoutePaths.privacyPolicy),
                ),
                const Divider(height: 1, color: LexiColors.neutral200),
                _LegalTile(
                  icon: Icons.description,
                  title: context.l10n.legalTermsOfUse,
                  subtitle: context.l10n.legalTermsSubtitle,
                  onTap: () => context.push(AppRoutePaths.termsOfUse),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LegalTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: LexiColors.brandBlack, size: 18),
      title: Text(title, style: LexiTypography.labelLg),
      subtitle: Text(subtitle, style: LexiTypography.bodySm),
      trailing: const Icon(
        Icons.arrow_back_ios_new,
        size: 16,
        color: LexiColors.neutral400,
      ),
    );
  }
}
