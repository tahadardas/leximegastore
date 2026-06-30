import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/images/image_prefetcher.dart';
import '../../design_system/lexi_motion.dart';
import '../../design_system/lexi_tokens.dart';
import '../../design_system/lexi_typography.dart';
import '../ui/lexi_alert.dart';
import 'add_to_cart_button.dart';
import 'lexi_countdown_timer.dart';
import 'product_card_image.dart';

enum ProductCardDensity { comfortable, compact, mini, ultraCompact }

class ProductCard extends StatefulWidget {
  final int? productId;
  final String name;
  final String? descriptionSnippet;
  final String price;
  final String? oldPrice;
  final String? imageUrl;
  final List<String>? imageUrls;
  final double rating;
  final int reviewsCount;
  final bool isWishlisted;
  final String? brandName;
  final String? badgeText;
  final int discountPercent;
  final String? heroTag;
  final int? imageMemCacheWidth;
  final bool canAddToCart;
  final ProductCardDensity density;
  final bool showDescription;
  final bool showBrand;
  final bool showRating;
  final bool showActionsRow;
  final bool showQuickActions;
  final bool showSaleCountdown;
  final bool showAddToCartSuccessAlert;
  final VoidCallback? onTap;
  final FutureOr<void> Function()? onAddToCart;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final int cartQty;
  final FutureOr<void> Function()? onShare;
  final FutureOr<void> Function()? onComment;
  final FutureOr<void> Function()? onBrandTap;
  final FutureOr<void> Function()? onWishlistToggle;
  final int wishlistCount;
  final bool requiresOptionSelection;

  const ProductCard({
    super.key,
    required this.name,
    this.productId,
    this.descriptionSnippet,
    required this.price,
    this.oldPrice,
    this.imageUrl,
    this.imageUrls,
    this.rating = 0,
    this.reviewsCount = 0,
    this.isWishlisted = false,
    this.brandName,
    this.badgeText,
    this.discountPercent = 0,
    this.heroTag,
    this.imageMemCacheWidth,
    this.canAddToCart = true,
    this.density = ProductCardDensity.compact,
    this.showDescription = true,
    this.showBrand = true,
    this.showRating = true,
    this.showActionsRow = true,
    this.showQuickActions = true,
    this.showSaleCountdown = false,
    this.showAddToCartSuccessAlert = false,
    this.onTap,
    this.onAddToCart,
    this.onIncrement,
    this.onDecrement,
    this.cartQty = 0,
    this.onShare,
    this.onComment,
    this.onBrandTap,
    this.onWishlistToggle,
    this.wishlistCount = 0,
    this.saleEndDate,
    this.requiresOptionSelection = false,
  });

  final DateTime? saleEndDate;

  static int resolveColumns(double width) {
    if (width >= 720) return 4;
    if (width >= 430) return 3;
    return 2;
  }

  static double resolveProductCardExtent({
    required double viewportWidth,
    required int columns,
  }) {
    if (columns == 2) return 386;
    if (columns == 3) return 356;
    return 336;
  }

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _pressed = false;
  String _prefetchedImageSignature = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<String> get _images {
    final merged = <String>[
      if ((widget.imageUrl ?? '').trim().isNotEmpty) widget.imageUrl!.trim(),
      ...?widget.imageUrls,
    ];

    final dedup = <String>[];
    final seen = <String>{};
    for (final item in merged) {
      final key = item.trim();
      if (key.isEmpty || seen.contains(key)) {
        continue;
      }
      seen.add(key);
      dedup.add(key);
      if (dedup.length >= 6) {
        break;
      }
    }

    return dedup;
  }

  String get _heroTag {
    if ((widget.heroTag ?? '').trim().isNotEmpty) {
      return widget.heroTag!.trim();
    }
    final id = widget.productId ?? widget.name.hashCode;
    return 'product-hero-$id';
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    final safeCurrentPage = images.isEmpty
        ? 0
        : _currentPage.clamp(0, images.length - 1).toInt();
    _scheduleSecondaryImagePrefetch(images);
    final now = DateTime.now();
    final saleExpired =
        widget.saleEndDate != null && !widget.saleEndDate!.isAfter(now);
    final hasOffer = !saleExpired && (widget.oldPrice ?? '').trim().isNotEmpty;
    final hasDiscountPercent = !saleExpired && widget.discountPercent > 0;
    final hasBadge =
        !saleExpired && (hasDiscountPercent || widget.badgeText != null);
    final showSaleCountdown =
        widget.showSaleCountdown &&
        widget.saleEndDate != null &&
        widget.saleEndDate!.isAfter(now);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 320.0;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final density = _resolveDensity(cardHeight, textScale);
        final isCompactCard =
            density == ProductCardDensity.compact ||
            density == ProductCardDensity.mini ||
            density == ProductCardDensity.ultraCompact;
        final isMiniCard =
            density == ProductCardDensity.mini ||
            density == ProductCardDensity.ultraCompact;
        final imageLayout = _resolveImageLayout(
          cardWidth: constraints.maxWidth,
          cardHeight: cardHeight,
          viewportWidth: MediaQuery.sizeOf(context).width,
          density: density,
        );

        final double titleBlockHeight = switch (density) {
          ProductCardDensity.comfortable => 50.0,
          ProductCardDensity.compact => 46.0,
          ProductCardDensity.mini => 42.0,
          ProductCardDensity.ultraCompact => 40.0,
        };

        final double mediaHeight = switch (density) {
          ProductCardDensity.comfortable => 154.0,
          ProductCardDensity.compact => 140.0,
          ProductCardDensity.mini => 124.0,
          ProductCardDensity.ultraCompact => 116.0,
        };

        final double pricePanelHeight = switch (density) {
          ProductCardDensity.comfortable => 60.0,
          ProductCardDensity.compact => 56.0,
          ProductCardDensity.mini || ProductCardDensity.ultraCompact => 52.0,
        };

        final double actionButtonSize = isCompactCard
            ? 40.0
            : LexiTouchTargets.min;
        final double actionHeight = actionButtonSize;

        final showOldPrice = hasOffer && !isMiniCard;
        final showQuickActions =
            widget.showQuickActions &&
            (widget.onShare != null || widget.onComment != null);

        return SizedBox(
          height: cardHeight,
          child: GestureDetector(
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            onTap: widget.onTap,
            child: AnimatedScale(
              scale: _pressed ? LexiMotion.tapScale : 1.0,
              duration: const Duration(milliseconds: 110),
              curve: LexiMotion.standardCurve,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: LexiColors.white,
                  borderRadius: BorderRadius.circular(LexiRadius.md),
                  border: Border.all(color: LexiColors.neutral200, width: 1.0),
                  boxShadow: LexiShadows.cardLow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(LexiRadius.md),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          ProductCardImage(
                            images: images,
                            currentPage: safeCurrentPage,
                            pageController: _pageController,
                            onPageChanged: (value) {
                              if (!mounted || _currentPage == value) {
                                return;
                              }
                              setState(() => _currentPage = value);
                            },
                            heroTag: _heroTag,
                            layout: imageLayout,
                            memCacheWidth: widget.imageMemCacheWidth ?? 480,
                            height: mediaHeight,
                          ),
                          if (widget.wishlistCount >= 5)
                            PositionedDirectional(
                              start: LexiSpacing.s12,
                              bottom: LexiSpacing.s12,
                              child: const _PopularBadge(),
                            ),

                          if (hasBadge)
                            PositionedDirectional(
                              top: LexiSpacing.s8,
                              end: LexiSpacing.s8, // Top-left in RTL
                              child: _DiscountBadge(
                                text: hasDiscountPercent
                                    ? '-${widget.discountPercent}%'
                                    : widget.badgeText,
                              ),
                            ),
                          if (widget.showRating && widget.rating > 0)
                            PositionedDirectional(
                              end: LexiSpacing.s8,
                              bottom: images.length > 1
                                  ? LexiSpacing.s24
                                  : LexiSpacing.s8,
                              child: _FloatingRatingBadge(
                                rating: widget.rating,
                                compact: isMiniCard,
                              ),
                            ),
                          if (images.length > 1)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: LexiSpacing.s8,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(images.length, (index) {
                                  final isActive = index == safeCurrentPage;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 110),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    width: isActive ? 14 : 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? LexiColors.primaryYellow
                                          : LexiColors.gray300,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                  );
                                }),
                              ),
                            ),
                        ],
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            10,
                            7,
                            10,
                            8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _ProductMetaBlock(
                                name: widget.name,
                                descriptionSnippet: widget.descriptionSnippet,
                                brandName: widget.brandName,
                                badgeText: widget.badgeText,
                                reviewsCount: widget.reviewsCount,
                                compact: isCompactCard,
                                isMini: isMiniCard,
                                showDescription: widget.showDescription,
                                showBrand: widget.showBrand,
                                showSaleCountdown: showSaleCountdown,
                                saleEndDate: widget.saleEndDate,
                                onBrandTap: widget.onBrandTap != null
                                    ? _handleBrandTap
                                    : null,
                                titleBlockHeight: titleBlockHeight,
                              ),
                              const Spacer(),
                              _ProductPricePanel(
                                price: widget.price,
                                oldPrice: showOldPrice ? widget.oldPrice : null,
                                height: pricePanelHeight,
                              ),
                              const SizedBox(height: 7),
                              if (widget.showActionsRow)
                                _ProductActionsRow(
                                  height: actionHeight,
                                  buttonSize: actionButtonSize,
                                  cartQty: widget.cartQty,
                                  canAddToCart: widget.canAddToCart,
                                  onAddToCart: _handleAddToCartTap,
                                  onIncrement: widget.onIncrement,
                                  onDecrement: widget.onDecrement,
                                  showQuickActions: showQuickActions,
                                  onShare: widget.onShare == null
                                      ? null
                                      : () => unawaited(_handleShareTap()),
                                  onComment: widget.onComment == null
                                      ? null
                                      : () => unawaited(_handleCommentTap()),
                                  isWishlisted: widget.isWishlisted,
                                  onWishlist: _handleWishlistTap,
                                  requiresOptionSelection:
                                      widget.requiresOptionSelection,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  ProductCardImageLayout _resolveImageLayout({
    required double cardWidth,
    required double cardHeight,
    required double viewportWidth,
    required ProductCardDensity density,
  }) {
    if (cardHeight <= 380 && cardWidth >= 190) {
      return ProductCardImageLayout.list;
    }
    if (density == ProductCardDensity.mini ||
        density == ProductCardDensity.ultraCompact) {
      return ProductCardImageLayout.grid;
    }
    if (cardWidth >= 320) {
      return ProductCardImageLayout.list;
    }
    if (viewportWidth >= 900 && cardWidth >= 220) {
      return ProductCardImageLayout.tablet;
    }
    return ProductCardImageLayout.grid;
  }

  ProductCardDensity _resolveDensity(double cardHeight, double textScale) {
    if (widget.density == ProductCardDensity.mini ||
        widget.density == ProductCardDensity.ultraCompact ||
        cardHeight <= 285 ||
        textScale > 1.15) {
      return widget.density == ProductCardDensity.ultraCompact
          ? ProductCardDensity.ultraCompact
          : ProductCardDensity.mini;
    }
    if (widget.density == ProductCardDensity.compact ||
        cardHeight <= 330 ||
        textScale > 1.02) {
      return ProductCardDensity.compact;
    }
    return ProductCardDensity.comfortable;
  }

  void _scheduleSecondaryImagePrefetch(List<String> images) {
    if (images.length <= 1 || kIsWeb) {
      return;
    }

    final signature = images.take(4).join('|');
    if (signature.isEmpty || signature == _prefetchedImageSignature) {
      return;
    }
    _prefetchedImageSignature = signature;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(
        ImagePrefetcher.prefetchSecondaryImages(
          context,
          images,
          maxSecondary: 1,
          staggerDelay: const Duration(milliseconds: 220),
          memCacheWidth: widget.imageMemCacheWidth ?? 480,
        ),
      );
    });
  }

  Future<void> _handleWishlistTap() async {
    await widget.onWishlistToggle?.call();
  }

  Future<void> _handleBrandTap() async {
    if (widget.onBrandTap == null) {
      return;
    }
    await Future<void>.sync(() => widget.onBrandTap!.call());
  }

  Future<void> _handleShareTap() async {
    await widget.onShare?.call();
  }

  Future<void> _handleCommentTap() async {
    await widget.onComment?.call();
  }

  Future<void> _handleAddToCartTap() async {
    if (!widget.canAddToCart) {
      if (!mounted) {
        return;
      }
      await LexiAlert.warning(
        context,
        text: 'هذا المنتج غير متاح للشراء حالياً',
      );
      return;
    }

    if (widget.onAddToCart == null) {
      return;
    }

    try {
      await _runFlyToCartAnimation();
      await widget.onAddToCart!.call();
    } catch (_) {
      if (!mounted) {
        return;
      }
      await LexiAlert.error(
        context,
        text: 'تعذر إضافة المنتج إلى السلة حالياً. حاول مجددًا.',
      );
    }
  }

  Future<void> _runFlyToCartAnimation() async {
    return;
  }
}

class _ProductMetaBlock extends StatelessWidget {
  final String name;
  final String? descriptionSnippet;
  final String? brandName;
  final String? badgeText;
  final int reviewsCount;
  final bool compact;
  final bool isMini;
  final bool showDescription;
  final bool showBrand;
  final bool showSaleCountdown;
  final DateTime? saleEndDate;
  final VoidCallback? onBrandTap;
  final double titleBlockHeight;

  const _ProductMetaBlock({
    required this.name,
    this.descriptionSnippet,
    this.brandName,
    this.badgeText,
    required this.reviewsCount,
    required this.compact,
    required this.isMini,
    required this.showDescription,
    required this.showBrand,
    required this.showSaleCountdown,
    this.saleEndDate,
    this.onBrandTap,
    required this.titleBlockHeight,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedBrandName = (brandName ?? '').trim();
    final hasBrand = normalizedBrandName.isNotEmpty;
    final showBrandChip = showBrand && hasBrand;
    final detailChipLabel = showBrandChip
        ? normalizedBrandName
        : ((badgeText ?? '').trim().isNotEmpty ? badgeText!.trim() : '');
    final description = (descriptionSnippet ?? '').trim();
    final showDescriptionLine =
        showDescription && !compact && !isMini && description.isNotEmpty;

    final now = DateTime.now();
    final hasCountdown =
        showSaleCountdown && saleEndDate != null && saleEndDate!.isAfter(now);
    final countdownSlotHeight = showSaleCountdown ? 24.0 : 0.0;
    const chipSlotHeight = 24.0;
    final descriptionSlotHeight = showDescription && !compact && !isMini
        ? 17.0
        : 0.0;
    const reviewsSlotHeight = 14.0;
    final blockHeight =
        countdownSlotHeight +
        chipSlotHeight +
        titleBlockHeight +
        descriptionSlotHeight +
        reviewsSlotHeight;

    return SizedBox(
      height: blockHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showSaleCountdown)
            SizedBox(
              height: countdownSlotHeight,
              child: hasCountdown
                  ? Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: LexiSpacing.s8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: LexiColors.neutral100,
                          borderRadius: BorderRadius.circular(
                            LexiRadius.button,
                          ),
                          border: Border.all(color: LexiColors.neutral200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.schedule,
                              size: 11,
                              color: LexiColors.discountRed,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: LexiCountdownTimer(
                                endTime: saleEndDate!,
                                boxColor: LexiColors.discountRed,
                                textStyle: LexiTypography.caption.copyWith(
                                  fontSize: 8.5,
                                  color: LexiColors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          SizedBox(
            height: chipSlotHeight,
            child: detailChipLabel.isNotEmpty
                ? Align(
                    alignment: Alignment.centerRight,
                    child: _BrandBadge(
                      label: detailChipLabel,
                      compact: compact,
                      onTap: showBrandChip && onBrandTap != null
                          ? onBrandTap
                          : null,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          SizedBox(
            height: titleBlockHeight,
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: LexiTypography.title.copyWith(
                fontSize: isMini ? 12.5 : 13.5,
                fontWeight: FontWeight.w800,
                height: 1.22,
                color: LexiColors.brandBlack,
              ),
            ),
          ),
          if (descriptionSlotHeight > 0)
            SizedBox(
              height: descriptionSlotHeight,
              child: showDescriptionLine
                  ? Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: LexiTypography.bodySm.copyWith(
                        color: LexiColors.neutral600,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          SizedBox(
            height: reviewsSlotHeight,
            child: reviewsCount > 0
                ? Text(
                    '($reviewsCount)',
                    style: LexiTypography.caption.copyWith(
                      color: LexiColors.neutral500,
                      fontSize: isMini ? 10 : 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _ProductPricePanel extends StatelessWidget {
  final String price;
  final String? oldPrice;
  final double height;

  const _ProductPricePanel({
    required this.price,
    this.oldPrice,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final hasOldPrice = (oldPrice ?? '').trim().isNotEmpty;
    return SizedBox(
      height: height,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 10, 5),
        decoration: BoxDecoration(
          color: LexiColors.neutral50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: LexiColors.neutral200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'السعر',
              maxLines: 1,
              style: LexiTypography.caption.copyWith(
                fontSize: 9.5,
                color: LexiColors.neutral500,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (hasOldPrice) ...[
                  Flexible(
                    child: Text(
                      oldPrice!.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LexiTypography.caption.copyWith(
                        color: LexiColors.neutral500,
                        decoration: TextDecoration.lineThrough,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      price,
                      maxLines: 1,
                      style: LexiTypography.priceMd.copyWith(
                        fontSize: height < 56 ? 16 : 17,
                        fontWeight: FontWeight.w900,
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
    );
  }
}

class _ProductActionsRow extends StatelessWidget {
  final double height;
  final double buttonSize;
  final int cartQty;
  final bool canAddToCart;
  final FutureOr<void> Function()? onAddToCart;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final bool showQuickActions;
  final FutureOr<void> Function()? onShare;
  final FutureOr<void> Function()? onComment;
  final bool isWishlisted;
  final FutureOr<void> Function()? onWishlist;

  final bool requiresOptionSelection;

  const _ProductActionsRow({
    required this.height,
    required this.buttonSize,
    required this.cartQty,
    required this.canAddToCart,
    this.onAddToCart,
    this.onIncrement,
    this.onDecrement,
    required this.showQuickActions,
    this.onShare,
    this.onComment,
    required this.isWishlisted,
    this.onWishlist,
    this.requiresOptionSelection = false,
  });

  @override
  Widget build(BuildContext context) {
    final double actionGap = 6.0;
    final secondaryAction = onShare ?? onComment;
    final secondaryIcon = onShare != null
        ? Icons.share_rounded
        : Icons.mode_comment_outlined;
    final secondaryTooltip = onShare != null ? 'مشاركة' : 'التعليقات';

    return SizedBox(
      height: height,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: cartQty > 0 ? 16 : 12,
              child: Align(
                alignment: Alignment.center,
                child: AddToCartButton(
                  qty: cartQty,
                  canAdd: canAddToCart,
                  onAdd: onAddToCart,
                  onIncrement: onIncrement,
                  onDecrement: onDecrement,
                  size: buttonSize,
                  iconSize: buttonSize <= 42 ? 18 : 20,
                  idleBackgroundColor: LexiColors.brandPrimary,
                  activeBackgroundColor: LexiColors.neutral200,
                  foregroundColor: LexiColors.brandBlack,
                  borderRadius: BorderRadius.circular(14),
                  requiresOptionSelection: requiresOptionSelection,
                ),
              ),
            ),
            if (showQuickActions && secondaryAction != null) ...[
              SizedBox(width: actionGap),
              Expanded(
                flex: 8,
                child: _LexiFooterActionButton(
                  height: buttonSize,
                  icon: secondaryIcon,
                  tooltip: secondaryTooltip,
                  iconColor: LexiColors.brandBlack,
                  onTap: secondaryAction,
                ),
              ),
            ],
            SizedBox(width: actionGap),
            Expanded(
              flex: 8,
              child: _LexiFooterActionButton(
                height: buttonSize,
                icon: isWishlisted
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                tooltip: 'المفضلة',
                iconColor: isWishlisted
                    ? LexiColors.error
                    : LexiColors.brandBlack,
                onTap: onWishlist,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingRatingBadge extends StatelessWidget {
  final double rating;
  final bool compact;

  const _FloatingRatingBadge({required this.rating, required this.compact});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LexiColors.white,
        borderRadius: BorderRadius.circular(LexiRadius.full),
        border: Border.all(color: LexiColors.neutral200),
        boxShadow: LexiShadows.cardLow,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: compact ? 7 : 8,
          vertical: compact ? 4 : 5,
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_rounded,
                size: 14,
                color: LexiColors.warning,
              ),
              const SizedBox(width: 3),
              Text(
                rating.toStringAsFixed(1),
                style: LexiTypography.caption.copyWith(
                  color: LexiColors.brandBlack,
                  fontSize: compact ? 10.5 : 11.5,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ignore: unused_element
class _CartActionButton extends StatelessWidget {
  final double height;
  final int qty;
  final bool canAddToCart;
  final FutureOr<void> Function()? onAddToCart;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  const _CartActionButton({
    required this.height,
    required this.qty,
    required this.canAddToCart,
    required this.onAddToCart,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    if (qty > 0) {
      return Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: LexiColors.brandPrimary,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: LexiColors.brandPrimary),
          boxShadow: LexiShadows.cardLow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _MiniQtyButton(icon: Icons.remove_rounded, onTap: onDecrement),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                '$qty',
                maxLines: 1,
                style: LexiTypography.body.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: LexiColors.brandBlack,
                ),
              ),
            ),
            _MiniQtyButton(icon: Icons.add_rounded, onTap: onIncrement),
          ],
        ),
      );
    }

    return _LexiFooterActionButton(
      height: height,
      icon: Icons.add_shopping_cart_rounded,
      tooltip: canAddToCart ? 'أضف للسلة' : 'غير متوفر',
      iconColor: canAddToCart ? LexiColors.brandBlack : LexiColors.gray500,
      backgroundColor: canAddToCart
          ? LexiColors.primaryYellow
          : LexiColors.neutral100,
      borderColor: canAddToCart
          ? LexiColors.primaryYellow
          : LexiColors.neutral200,
      boxShadow: canAddToCart ? LexiShadows.cardLow : null,
      onTap: canAddToCart ? onAddToCart : null,
    );
  }
}

class _MiniQtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _MiniQtyButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LexiRadius.sm),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 16, color: LexiColors.brandBlack),
        ),
      ),
    );
  }
}

class _LexiFooterActionButton extends StatelessWidget {
  final double height;
  final IconData icon;
  final String tooltip;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;
  final List<BoxShadow>? boxShadow;
  final FutureOr<void> Function()? onTap;

  const _LexiFooterActionButton({
    required this.height,
    required this.icon,
    required this.tooltip,
    required this.iconColor,
    this.backgroundColor = LexiColors.neutral50,
    this.borderColor = LexiColors.neutral200,
    this.boxShadow,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null ? null : () => unawaited(Future.sync(onTap!)),
        borderRadius: BorderRadius.circular(LexiRadius.sm),
        child: Tooltip(
          message: tooltip,
          child: Container(
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(LexiRadius.sm),
              border: Border.all(color: borderColor),
              boxShadow: boxShadow,
            ),
            child: Icon(icon, size: height <= 38 ? 20 : 22, color: iconColor),
          ),
        ),
      ),
    );
  }
}

class _BrandBadge extends StatelessWidget {
  final String label;
  final bool compact;
  final VoidCallback? onTap;

  const _BrandBadge({required this.label, this.compact = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final maxWidth = compact ? 132.0 : 165.0;
    final horizontalPad = compact ? 7.0 : 9.0;
    final verticalPad = compact ? 3.0 : 4.0;
    final iconSize = compact ? 7.0 : 8.0;
    final fontSize = compact ? 9.3 : 10.5;
    final chip = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPad,
        vertical: verticalPad,
      ),
      decoration: BoxDecoration(
        color: LexiColors.brandPrimary.withValues(alpha: 0.16),
        border: Border.all(
          color: LexiColors.brandPrimary.withValues(alpha: 0.52),
          width: 1.1,
        ),
        borderRadius: BorderRadius.circular(LexiRadius.button),
        boxShadow: [
          BoxShadow(
            color: LexiColors.brandPrimary.withValues(alpha: 0.14),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            size: 8,
            color: LexiColors.brandBlack,
          ),
          SizedBox(width: compact ? 4 : 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LexiTypography.caption.copyWith(
                color: LexiColors.brandBlack,
                fontSize: fontSize,
                fontWeight: FontWeight.w900,
                height: 1.05,
              ),
            ),
          ),
          SizedBox(width: compact ? 4 : 5),
          Icon(
            Icons.chevron_left_rounded,
            size: iconSize + 2,
            color: LexiColors.neutral700,
          ),
        ],
      ),
    );

    if (onTap == null) {
      return chip;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LexiRadius.button),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.centerRight,
          child: chip,
        ),
      ),
    );
  }
}

class _DiscountBadge extends StatelessWidget {
  final String? text;

  const _DiscountBadge({this.text});

  @override
  Widget build(BuildContext context) {
    final label = (text ?? '').trim();
    if (label.isEmpty) return const SizedBox.shrink();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: LexiColors.error,
        borderRadius: BorderRadius.circular(LexiRadius.full),
        boxShadow: LexiShadows.cardLow,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: LexiSpacing.s8,
          vertical: 4,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: LexiTypography.caption.copyWith(
            color: LexiColors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _PopularBadge extends StatelessWidget {
  const _PopularBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: LexiColors.warning,
        borderRadius: BorderRadius.circular(LexiRadius.button),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department,
            size: 10,
            color: LexiColors.white,
          ),
          const SizedBox(width: 4),
          Text(
            'رائج',
            style: LexiTypography.caption.copyWith(
              color: LexiColors.white,
              fontWeight: FontWeight.w900,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
