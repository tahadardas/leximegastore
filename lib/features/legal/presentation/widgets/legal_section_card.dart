import 'package:flutter/material.dart';

import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/lexi_ui/lexi_card.dart';

class LegalSectionCard extends StatelessWidget {
  final String title;
  final List<String> paragraphs;

  const LegalSectionCard({
    super.key,
    required this.title,
    required this.paragraphs,
  });

  @override
  Widget build(BuildContext context) {
    return LexiCard(
      padding: const EdgeInsets.all(LexiSpacing.s16),
      boxShadow: LexiShadows.cardLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: LexiTypography.h4),
          const SizedBox(height: LexiSpacing.s8),
          for (final paragraph in paragraphs) ...[
            Text(paragraph, style: LexiTypography.bodyMd),
            const SizedBox(height: LexiSpacing.s8),
          ],
        ],
      ),
    );
  }
}



