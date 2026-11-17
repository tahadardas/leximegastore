import 'package:flutter/material.dart';

import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../widgets/legal_section_card.dart';
import '../../../../l10n/l10n.dart';

class TermsOfUsePage extends StatelessWidget {
  const TermsOfUsePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexiColors.neutral50,
      appBar: LexiAppBar(title: context.l10n.legalTermsOfUse),
      body: ListView(
        padding: const EdgeInsets.all(LexiSpacing.s16),
        children: [
          _IntroText(),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.termsUseTitle,
            paragraphs: [
              context.l10n.termsUseBody1,
              context.l10n.termsUseBody2,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.termsAccountsTitle,
            paragraphs: [
              context.l10n.termsAccountsBody1,
              context.l10n.legalPasswordBody,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.termsOrdersTitle,
            paragraphs: [
              context.l10n.termsOrdersBody1,
              context.l10n.termsOrdersBody2,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.termsPaymentTitle,
            paragraphs: [
              context.l10n.termsPaymentBody1,
              context.l10n.termsPaymentBody2,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.termsCancelTitle,
            paragraphs: [
              context.l10n.termsCancelBody,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.termsLiabilityTitle,
            paragraphs: [
              context.l10n.termsLiabilityBody,
            ],
          ),
          SizedBox(height: LexiSpacing.s12),
          LegalSectionCard(
            title: context.l10n.termsContactTitle,
            paragraphs: [
              context.l10n.termsContactBody,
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
      context.l10n.termsFooter,
      style: LexiTypography.bodyLg.copyWith(color: LexiColors.textSecondary),
    );
  }
}
