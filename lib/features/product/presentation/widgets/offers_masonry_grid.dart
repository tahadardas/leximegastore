import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../features/cart/domain/entities/cart_item.dart';
import '../../../../shared/widgets/product_card.dart';
import '../../../../shared/widgets/product_card_skeleton.dart';
import '../../domain/entities/product_entity.dart';
import '../../../../ui/widgets/lexi_safe_bottom.dart';

class OffersMasonryGrid extends StatelessWidget {
  final ScrollController controller;
  final List<ProductEntity> products;
  final Set<int> wishlistIds;
  final bool isLoadingMore;
  final int loadingPlaceholdersCount;
  final Future<void> Function() onRefresh;
  final ValueChanged<ProductEntity> onProductTap;
  final Future<void> Function(ProductEntity product) onWishlistTap;
  final Future<void> Function(ProductEntity product) onAddToCartTap;
  final Future<void> Function(ProductEntity product) onShareTap;
  final Future<void> Function(ProductEntity product) onCommentTap;
  final Future<void> Function(ProductEntity product)? onBrandTap;
  final List<CartItem> cartItems;
  final void Function(ProductEntity product)? onCartIncrement;
  final void Function(ProductEntity product)? onCartDecrement;

  const OffersMasonryGrid({
    super.key,
    required this.controller,
    required this.products,
    required this.wishlistIds,
    required this.isLoadingMore,
    required this.loadingPlaceholdersCount,
    required this.onRefresh,
    required this.onProductTap,
    required this.onWishlistTap,
    required this.onAddToCartTap,
    required this.onShareTap,
    required this.onCommentTap,
    this.onBrandTap,
    this.cartItems = const [],
    this.onCartIncrement,
    this.onCartDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final itemCount =
        products.length + (isLoadingMore ? loadingPlaceholdersCount : 0);

    final cartQtyByKey = {for (final item in cartItems) item.cartKey: item.qty};

    return RefreshIndicator(
      color: LexiColors.brandPrimary,
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = _columnsForWidth(constraints.maxWidth);
          final density = columns >= 3
              ? ProductCardDensity.mini
              : ProductCardDensity.compact;

          return GridView.builder(
            controller: controller,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: LexiLayout.scrollPadding(
              context,
              start: LexiSpacing.md,
              top: 0,
              end: LexiSpacing.md,
              bottom: 20,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: LexiSpacing.md,
              mainAxisSpacing: LexiSpacing.md,
              mainAxisExtent: ProductCard.resolveProductCardExtent(
                viewportWidth: constraints.maxWidth,
                columns: columns,
              ),
            ),
            itemCount: itemCount,
            itemBuilder: (context, index) {
              if (index >= products.length) {
                return ProductCardSkeleton(density: density);
              }

              final product = products[index];
              final cKey = '${product.id}';
              final cQty = product.requiresOptionSelection
                  ? 0
                  : cartQtyByKey[cKey] ?? 0;
              return RepaintBoundary(
                child: ProductCard(
                  requiresOptionSelection: product.requiresOptionSelection,
                  productId: product.id,
                  density: density,
                  heroTag: 'offers-grid-${product.id}',
                  name: product.name,
                  descriptionSnippet: null,
                  price: CurrencyFormatter.formatAmountOrUnavailable(
                    product.effectivePrice,
                  ),
                  oldPrice: product.hasDiscount
                      ? CurrencyFormatter.formatAmount(product.regularPrice)
                      : null,
                  imageUrls: product.effectiveCardImages,
                  rating: product.rating,
                  reviewsCount: product.reviewsCount,
                  brandName: product.brandName,
                  onBrandTap: onBrandTap == null
                      ? null
                      : () => onBrandTap!(product),
                  discountPercent: product.discountPercentage,
                  badgeText: product.hasDiscount ? '\u062e\u0635\u0645' : null,
                  isWishlisted: wishlistIds.contains(product.id),
                  canAddToCart: product.inStock && product.effectivePrice > 0,
                  cartQty: cQty,
                  onIncrement:
                      !product.requiresOptionSelection &&
                          onCartIncrement != null
                      ? () => onCartIncrement!(product)
                      : null,
                  onDecrement:
                      !product.requiresOptionSelection &&
                          onCartDecrement != null
                      ? () => onCartDecrement!(product)
                      : null,
                  showDescription: false,
                  showBrand: false,
                  showRating: false,
                  onTap: () => onProductTap(product),
                  onWishlistToggle: () => onWishlistTap(product),
                  onAddToCart: () => onAddToCartTap(product),
                  onShare: () => onShareTap(product),
                  onComment: () => onCommentTap(product),
                  showSaleCountdown:
                      product.hasDiscount && product.saleEndDate != null,
                  saleEndDate: product.saleEndDate,
                  wishlistCount: product.wishlistCount,
                ),
              );
            },
          );
        },
      ),
    );
  }

  int _columnsForWidth(double width) {
    if (width >= 1200) {
      return 4;
    }
    if (width >= 800) {
      return 3;
    }
    return 2;
  }
}
