import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/color_swatch_mapper.dart';
import '../../design_system/lexi_tokens.dart';
import '../../design_system/lexi_typography.dart';
import '../../features/cart/domain/entities/cart_item.dart';
import '../../features/product/domain/entities/product_entity.dart';
import '../../features/product/domain/entities/product_extras.dart';
import '../../features/product/presentation/controllers/product_extras_controller.dart';
import 'app_button.dart';
import 'lexi_network_image.dart';
import '../../l10n/l10n.dart';

class VariationPickerDialog extends ConsumerStatefulWidget {
  final ProductEntity product;

  const VariationPickerDialog({super.key, required this.product});

  static Future<CartItem?> show(BuildContext context, ProductEntity product) {
    return showModalBottomSheet<CartItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VariationPickerDialog(product: product),
    );
  }

  @override
  ConsumerState<VariationPickerDialog> createState() =>
      _VariationPickerDialogState();
}

class _VariationPickerDialogState extends ConsumerState<VariationPickerDialog> {
  ProductVariationOption? _selectedVariation;

  @override
  Widget build(BuildContext context) {
    final extrasAsync = ref.watch(
      productDetailsExtrasProvider(widget.product.id),
    );

    return Container(
      decoration: const BoxDecoration(
        color: LexiColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LexiRadius.sheet),
        ),
      ),
      padding: EdgeInsets.only(
        top: LexiSpacing.s24,
        left: LexiSpacing.s20,
        right: LexiSpacing.s20,
        bottom: MediaQuery.of(context).padding.bottom + LexiSpacing.s20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.variationPickTitle,
                      style: LexiTypography.h4.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.product.name,
                      style: LexiTypography.bodyMd.copyWith(
                        color: LexiColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: LexiSpacing.s24),
          extrasAsync.when(
            data: (extras) {
              final variations = extras.variations
                  .where((v) => v.inStock)
                  .toList();

              if (variations.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: LexiSpacing.s40),
                  child: Center(
                    child: Text(
                      context.l10n.variationNone,
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: variations.map((v) {
                      final isSelected = _selectedVariation?.id == v.id;

                      return _VariationOptionDot(
                        option: v,
                        selected: isSelected,
                        onTap: () => setState(() => _selectedVariation = v),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: LexiSpacing.s32),
                  AppButton(
                    label: context.l10n.addToCart,
                    isLoading: false,
                    onPressed: _selectedVariation == null
                        ? null
                        : () {
                            final variant = _selectedVariation!;
                            final item = CartItem(
                              productId: widget.product.id,
                              variationId: variant.id,
                              name: widget.product.name,
                              variationLabel: variant.label,
                              price: variant.price > 0
                                  ? variant.price
                                  : widget.product.price,
                              image:
                                  variant.imageUrl ??
                                  widget.product.primaryImage,
                              qty: 1,
                            );
                            Navigator.pop(context, item);
                          },
                  ),
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: LexiSpacing.s40),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: LexiSpacing.s40),
              child: Center(child: Text(context.l10n.variationFetchError(err))),
            ),
          ),
        ],
      ),
    );
  }
}

class _VariationOptionDot extends StatelessWidget {
  final ProductVariationOption option;
  final bool selected;
  final VoidCallback onTap;

  const _VariationOptionDot({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = _variationLabel(option);
    final swatchColor = ColorSwatchMapper.map(label) ?? LexiColors.neutral200;
    final textColor = swatchColor.computeLuminance() > 0.55
        ? LexiColors.textPrimary
        : LexiColors.white;
    final imageUrl = option.imageUrl?.trim() ?? '';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(LexiRadius.full),
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              duration: LexiDurations.fast,
              scale: selected ? 1.05 : 1,
              child: AnimatedContainer(
                duration: LexiDurations.fast,
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: LexiColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? LexiColors.brandPrimary
                        : LexiColors.neutral300,
                    width: selected ? 2.5 : 1,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: LexiColors.brandPrimary.withValues(
                              alpha: 0.18,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: ClipOval(
                        child: imageUrl.isNotEmpty
                            ? LexiNetworkImage(
                                imageUrl: imageUrl,
                                fit: BoxFit.cover,
                                errorWidget: _VariationColorFallback(
                                  color: swatchColor,
                                  textColor: textColor,
                                  label: label,
                                ),
                              )
                            : _VariationColorFallback(
                                color: swatchColor,
                                textColor: textColor,
                                label: label,
                              ),
                      ),
                    ),
                    if (selected)
                      PositionedDirectional(
                        end: -2,
                        bottom: -2,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: LexiColors.brandPrimary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: LexiColors.white,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: LexiColors.textPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: LexiTypography.caption.copyWith(
                fontSize: 10,
                color: selected
                    ? LexiColors.textPrimary
                    : LexiColors.neutral600,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VariationColorFallback extends StatelessWidget {
  final Color color;
  final Color textColor;
  final String label;

  const _VariationColorFallback({
    required this.color,
    required this.textColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Center(
        child: Text(
          _initialLetter(label),
          style: LexiTypography.caption.copyWith(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}

String _variationLabel(ProductVariationOption option) {
  final base = option.color.trim().isNotEmpty
      ? option.color.trim()
      : option.label.trim();
  if (base.isEmpty) {
    return 'لون';
  }

  final lower = base.toLowerCase();
  if (!lower.contains('color') && !lower.contains('لون')) {
    return base;
  }

  if (base.contains(':')) {
    final afterColon = base.split(':').last.trim();
    if (afterColon.isNotEmpty) {
      return afterColon;
    }
  }

  final cleaned = base
      .replaceAll(RegExp('color', caseSensitive: false), '')
      .replaceAll('لون', '')
      .replaceAll(':', '')
      .trim();
  return cleaned.isEmpty ? base : cleaned;
}

String _initialLetter(String text) {
  final value = text.trim();
  if (value.isEmpty) {
    return '?';
  }
  return value.substring(0, 1).toUpperCase();
}
