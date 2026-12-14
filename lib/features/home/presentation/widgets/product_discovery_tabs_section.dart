import '../../../../l10n/l10n.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/product_card.dart';
import '../../../../shared/widgets/lexi_network_image.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../../../product/domain/entities/product_entity.dart';
import '../../../product/presentation/widgets/product_visual_badge.dart';
import '../../domain/entities/home_section_entity.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';

class ProductDiscoveryTabsSection extends StatefulWidget {
  final HomeSectionEntity section;
  final Set<int> wishlistIds;
  final List<CartItem> cartItems;
  final void Function(ProductEntity) onWishlistTap;
  final void Function(ProductEntity) onAddToCartTap;
  final void Function(ProductEntity) onIncrement;
  final void Function(ProductEntity) onDecrement;
  final void Function(ProductEntity) onShareTap;
  final void Function(ProductEntity) onCommentTap;

  const ProductDiscoveryTabsSection({
    super.key,
    required this.section,
    required this.wishlistIds,
    required this.cartItems,
    required this.onWishlistTap,
    required this.onAddToCartTap,
    required this.onIncrement,
    required this.onDecrement,
    required this.onShareTap,
    required this.onCommentTap,
  });

  @override
  State<ProductDiscoveryTabsSection> createState() =>
      _ProductDiscoveryTabsSectionState();
}

class _ProductDiscoveryTabsSectionState
    extends State<ProductDiscoveryTabsSection> {
  int _activeTabIndex = 0;

  Color _parseColor(String hexStr, Color fallback) {
    try {
      var cleanHex = hexStr.trim().replaceAll('#', '');
      if (cleanHex.length == 6) {
        cleanHex = 'FF$cleanHex';
      }
      return Color(int.parse(cleanHex, radix: 16));
    } catch (_) {
      return fallback;
    }
  }

  IconData _getIconData(String key) {
    switch (key.trim().toLowerCase()) {
      case 'new_arrivals':
      case 'new':
        return Icons.star_border_rounded;
      case 'trending':
      case 'featured':
        return Icons.trending_up_rounded;
      case 'exclusive_online':
      case 'exclusive':
        return Icons.phone_android_rounded;
      case 'weekly_offers':
      case 'offers':
        return Icons.local_offer_outlined;
      case 'clearance':
        return Icons.percent_rounded;
      case 'refurbished':
        return Icons.build_circle_outlined;
      case 'stationary':
      case 'pencil':
        return Icons.edit_note_rounded;
      case 'bags':
      case 'bag':
        return Icons.shopping_bag_outlined;
      case 'educational':
      case 'school':
        return Icons.school_outlined;
      default:
        return Icons.auto_awesome_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.section.tabs
        .where((t) => t.isActive && t.items.isNotEmpty)
        .toList();

    if (tabs.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_activeTabIndex >= tabs.length) {
      _activeTabIndex = 0;
    }

    final activeTab = tabs[_activeTabIndex];
    final title = widget.section.titleAr.isNotEmpty
        ? widget.section.titleAr
        : context.l10n.discoverOurTopPicks;
    final subtitle = widget.section.subtitleAr;
    final productRailHeight = ProductCard.resolveProductCardExtent(
      viewportWidth: MediaQuery.sizeOf(context).width,
      columns: 2,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: LexiSpacing.s16,
            vertical: LexiSpacing.s12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: LexiTypography.h2.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: LexiColors.brandBlack,
                ),
                textAlign: TextAlign.start,
                textDirection: Directionality.of(context),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: LexiTypography.bodySm.copyWith(
                    color: LexiColors.neutral500,
                  ),
                  textAlign: TextAlign.start,
                  textDirection: Directionality.of(context),
                ),
              ],
            ],
          ),
        ),

        // Tabs Horizontal Scroll List
        SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s12),
            itemCount: tabs.length,
            itemBuilder: (context, index) {
              final tab = tabs[index];
              final isActive = index == _activeTabIndex;

              final tabBg = _parseColor(
                tab.backgroundColor,
                const Color(0xFFFFECE2),
              );
              final tabAccent = _parseColor(
                tab.accentColor,
                const Color(0xFFFF763B),
              );

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      if (_activeTabIndex == index) return;
                      setState(() {
                        _activeTabIndex = index;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isActive ? tabBg : LexiColors.neutral50,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isActive ? tabAccent : LexiColors.neutral200,
                          width: isActive ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (tab.iconUrl.isNotEmpty)
                            ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                isActive ? tabAccent : LexiColors.neutral500,
                                BlendMode.srcIn,
                              ),
                              child: LexiNetworkImage(
                                imageUrl: tab.iconUrl,
                                width: 18,
                                height: 18,
                                fit: BoxFit.contain,
                                placeholder: const SizedBox(
                                  width: 18,
                                  height: 18,
                                ),
                                errorWidget: Icon(
                                  _getIconData(tab.iconKey),
                                  size: 18,
                                  color: isActive
                                      ? tabAccent
                                      : LexiColors.neutral500,
                                ),
                              ),
                            )
                          else
                            Icon(
                              _getIconData(tab.iconKey),
                              size: 18,
                              color: isActive
                                  ? tabAccent
                                  : LexiColors.neutral500,
                            ),
                          const SizedBox(width: 6),
                          Text(
                            tab.titleAr,
                            style: LexiTypography.bodySmallBold.copyWith(
                              color: isActive
                                  ? tabAccent
                                  : LexiColors.neutral700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 14),

        // Products Horizontal Scroll List with Transition
        if (activeTab.items.isEmpty)
          SizedBox(
            height: productRailHeight,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 48,
                    color: LexiColors.neutral400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.noProductsInThisTabRight,
                    style: LexiTypography.body.copyWith(
                      color: LexiColors.neutral600,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.08, 0.0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey<int>(activeTab.id),
              child: SizedBox(
                height: productRailHeight,
                child: () {
                  final cartQtyByKey = {
                    for (final item in widget.cartItems) item.cartKey: item.qty,
                  };
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: LexiSpacing.s12,
                    ),
                    itemCount: activeTab.items.length,
                    itemBuilder: (context, index) {
                      final product = activeTab.items[index];
                      final tag = 'discovery-${activeTab.id}-${product.id}';

                      final pCartKey = '${product.id}';
                      final pCartQty = product.requiresOptionSelection
                          ? 0
                          : cartQtyByKey[pCartKey] ?? 0;
                      final visualBadge = resolveProductBadge(product);

                      return Container(
                        width: 172, // Width of product card in horizontal rail
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: RepaintBoundary(
                          child: ProductCard(
                            productId: product.id,
                            density: ProductCardDensity.compact,
                            heroTag: tag,
                            name: product.name,
                            descriptionSnippet:
                                product.shortDescription.isNotEmpty
                                ? product.shortDescription
                                : product.description,
                            price: CurrencyFormatter.formatAmountOrUnavailable(
                              product.effectivePrice,
                            ),
                            oldPrice: product.hasDiscount
                                ? CurrencyFormatter.formatAmount(
                                    product.regularPrice,
                                  )
                                : null,
                            imageUrls: product.effectiveCardImages,
                            rating: product.rating,
                            reviewsCount: product.reviewsCount,
                            brandName: product.brandName,
                            onBrandTap: product.brandName.trim().isNotEmpty
                                ? () {
                                    context.push(
                                      AppRoutePaths.brandProductsFromCard(
                                        brandName: product.brandName,
                                        brandId: product.brandId,
                                      ),
                                    );
                                  }
                                : null,
                            discountPercent: product.discountPercentage,
                            badgeText: visualBadge?.label,
                            isWishlisted: widget.wishlistIds.contains(
                              product.id,
                            ),
                            canAddToCart:
                                product.inStock && product.effectivePrice > 0,
                            cartQty: pCartQty,
                            onIncrement: product.requiresOptionSelection
                                ? null
                                : () => widget.onIncrement(product),
                            onDecrement: product.requiresOptionSelection
                                ? null
                                : () => widget.onDecrement(product),
                            showSaleCountdown: false,
                            showAddToCartSuccessAlert: false,
                            onTap: () => context.push(
                              '/product/${product.id}?hero=$tag',
                            ),
                            onWishlistToggle: () async =>
                                widget.onWishlistTap(product),
                            onAddToCart: () => widget.onAddToCartTap(product),
                            onShare: () => widget.onShareTap(product),
                            onComment: () => widget.onCommentTap(product),
                            saleEndDate: product.saleEndDate,
                            wishlistCount: product.wishlistCount,
                          ),
                        ),
                      );
                    },
                  );
                }(),
              ),
            ),
          ),

        const SizedBox(height: 12),
      ],
    );
  }
}
