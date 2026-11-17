import 'package:flutter/material.dart';

import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../widgets/legal_section_card.dart';
import '../../../../l10n/l10n.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexiColors.neutral50,
      appBar: LexiAppBar(title: context.l10n.legalPrivacyPolicy),
      body: ListView(
        padding: const EdgeInsets.all(LexiSpacing.s16),
        children: [
          _IntroText(),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.privacyCollectTitle,
            paragraphs: [
              context.l10n.privacyCollectBody1,
              context.l10n.privacyCollectBody2,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.privacyWhyTitle,
            paragraphs: [
              context.l10n.privacyWhyBody,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.privacyShareTitle,
            paragraphs: [
              context.l10n.privacyShareBody,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.privacyStorageTitle,
            paragraphs: [
              context.l10n.privacyStorageBody,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.privacyRetentionTitle,
            paragraphs: [
              context.l10n.privacyRetentionBody,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.privacyRightsTitle,
            paragraphs: [
              context.l10n.privacyRightsBody,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.privacyContactTitle,
            paragraphs: [
              context.l10n.privacyContactBody,
            ],
          ),
        ],
      ),
    );
  }
}

class _IntroText extends StatelessWidget {
  const _IntroText();

  @override
  Widget build(BuildContext context) {
    return Text(
      context.l10n.privacyFooter,
      style: LexiTypography.bodyLg.copyWith(color: LexiColors.textSecondary),
    );
  }
}
