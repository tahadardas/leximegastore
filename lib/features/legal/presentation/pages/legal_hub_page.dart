import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../../../../shared/widgets/lexi_ui/lexi_card.dart';

class LegalHubPage extends StatelessWidget {
  const LegalHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexiColors.neutral50,
      appBar: const LexiAppBar(title: 'الشروط والخصوصية'),
      body: ListView(
        padding: const EdgeInsets.all(LexiSpacing.s16),
        children: [
          Text(
            'يمكنك مراجعة شروط استخدام التطبيق وسياسة الخصوصية في أي وقت.',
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
                  icon: FontAwesomeIcons.shieldHalved,
                  title: 'سياسة الخصوصية',
                  subtitle: 'ما البيانات التي نجمعها ولماذا وكيف نحميها',
                  onTap: () => context.push(AppRoutePaths.privacyPolicy),
                ),
                const Divider(height: 1, color: LexiColors.neutral200),
                _LegalTile(
                  icon: FontAwesomeIcons.fileContract,
                  title: 'شروط الاستخدام',
                  subtitle: 'قواعد استخدام التطبيق والطلبات والدفع والتوصيل',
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
      leading: FaIcon(icon, color: LexiColors.brandBlack, size: 18),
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
