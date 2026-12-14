import '../../../l10n/l10n.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../design_system/lexi_tokens.dart';
import '../../../design_system/lexi_typography.dart';
import '../../../shared/widgets/lexi_network_image.dart';

class SearchProductTile extends StatelessWidget {
  final int id;
  final String name;
  final String imageUrl;
  final double price;
  final double regularPrice;
  final double salePrice;
  final double rating;
  final int reviewsCount;
  final bool inStock;
  final VoidCallback onTap;

  const SearchProductTile({
    super.key,
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.regularPrice,
    required this.salePrice,
    required this.rating,
    required this.reviewsCount,
    required this.inStock,
    required this.onTap,
  });

  bool get _hasDiscount =>
      salePrice > 0 && regularPrice > 0 && salePrice < regularPrice;

  @override
  Widget build(BuildContext context) {
    final effectivePrice = _hasDiscount ? salePrice : price;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LexiRadius.md),
        child: Ink(
          padding: const EdgeInsets.all(LexiSpacing.s8),
          decoration: BoxDecoration(
            color: LexiColors.brandWhite,
            borderRadius: BorderRadius.circular(LexiRadius.md),
            border: Border.all(color: LexiColors.neutral200),
            boxShadow: LexiShadows.cardLow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 68,
                      height: 68,
                      child: LexiNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: Container(
                          color: LexiColors.neutral100,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            size: 18,
                            color: LexiColors.neutral400,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_hasDiscount)
                    PositionedDirectional(
                      top: 4,
                      start: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: LexiColors.error,
                          borderRadius: BorderRadius.circular(
                            LexiRadius.button,
                          ),
                        ),
                        child: Text(
                          context.l10n.sale,
                          style: LexiTypography.caption.copyWith(
                            color: LexiColors.brandWhite,
                            fontWeight: FontWeight.w900,
                            fontSize: 9,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  if (rating > 0)
                    PositionedDirectional(
                      end: 4,
                      bottom: 4,
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 5,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: LexiColors.white,
                          borderRadius: BorderRadius.circular(LexiRadius.full),
                          boxShadow: LexiShadows.cardLow,
                          border: Border.all(color: LexiColors.neutral200),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 11,
                                color: LexiColors.warning,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                rating.toStringAsFixed(1),
                                style: LexiTypography.caption.copyWith(
                                  color: LexiColors.brandBlack,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  height: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: LexiSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: LexiTypography.bodyMd.copyWith(
                        fontWeight: FontWeight.w800,
                        color: LexiColors.brandBlack,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: LexiSpacing.s4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: LexiSpacing.s8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: LexiColors.neutral50,
                        borderRadius: BorderRadius.circular(LexiRadius.sm),
                        border: Border.all(color: LexiColors.neutral200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\u0627\u0644\u0633\u0639\u0631',
                            style: LexiTypography.caption.copyWith(
                              color: LexiColors.neutral500,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (_hasDiscount) ...[
                                Flexible(
                                  child: Text(
                                    CurrencyFormatter.formatAmount(
                                      regularPrice,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: LexiTypography.bodySm.copyWith(
                                      color: LexiColors.neutral500,
                                      decoration: TextDecoration.lineThrough,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                flex: 2,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: Text(
                                    CurrencyFormatter.formatAmountOrUnavailable(
                                      effectivePrice,
                                    ),
                                    maxLines: 1,
                                    style: LexiTypography.priceStyle.copyWith(
                                      fontSize: 15,
                                      color: LexiColors.brandBlack,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: LexiSpacing.s4),
                    Row(
                      children: [
                        if (reviewsCount > 0)
                          Text(
                            '($reviewsCount)',
                            style: LexiTypography.bodySm.copyWith(
                              color: LexiColors.neutral600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (!inStock) ...[
                          const SizedBox(width: 8),
                          Text(
                            context.l10n.notAvailable,
                            style: LexiTypography.bodySm.copyWith(
                              color: LexiColors.error,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: LexiColors.neutral100,
                  borderRadius: BorderRadius.circular(LexiRadius.button),
                ),
                child: const Icon(
                  Icons.chevron_left,
                  color: LexiColors.neutral500,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
