import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/ai/ai_reco_api.dart';
import '../../../../core/session/app_session.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/services/share_service.dart';
import '../../../../shared/ui/lexi_alert.dart';
import '../../../../shared/widgets/product_card.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/widgets/lexi_ui/lexi_horizontal_strip_skeleton.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../cart/presentation/utils/product_cart_actions.dart';
import '../../../wishlist/presentation/controllers/wishlist_controller.dart';
import '../../../../l10n/l10n.dart';

class AIForYouSection extends ConsumerWidget {
  const AIForYouSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(forYouProductsProvider);

    return asyncData.when(
      data: (products) {
        if (products.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s12),
              child: Text(context.l10n.pickedForYou, style: LexiTypography.h3),
            ),
            const SizedBox(height: LexiSpacing.s12),
            SizedBox(
              height: ProductCard.resolveProductCardExtent(
                viewportWidth: MediaQuery.sizeOf(context).width,
                columns: 2,
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: LexiSpacing.s12,
                ),
                itemCount: products.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: LexiSpacing.s12),
                itemBuilder: (context, index) {
                  final p = products[index];
                  final wishlistIds = ref.watch(wishlistIdsProvider);
                  final isWishlisted = wishlistIds.contains(p.id);
                  final cItems =
                      ref.watch(cartControllerProvider).valueOrNull?.items ??
                      const <CartItem>[];
                  final cKey = '${p.id}';
                  final cQty = p.requiresOptionSelection
                      ? 0
                      : cItems
                                .where((e) => e.cartKey == cKey)
                                .firstOrNull
                                ?.qty ??
                            0;

                  return SizedBox(
                    width: 206,
                    child: ProductCard(
                      productId: p.id,
                      density: ProductCardDensity.compact,
                      heroTag: 'ai-for-you-${p.id}',
                      name: p.name,
                      descriptionSnippet: p.shortDescription.isNotEmpty
                          ? p.shortDescription
                          : p.description,
                      price: CurrencyFormatter.formatAmount(p.effectivePrice),
                      oldPrice: p.hasDiscount
                          ? CurrencyFormatter.formatAmount(p.regularPrice)
                          : null,
                      imageUrls: p.effectiveCardImages,
                      rating: p.rating,
                      reviewsCount: p.reviewsCount,
                      brandName: p.brandName,
                      onBrandTap: p.brandName.trim().isNotEmpty
                          ? () {
                              context.push(
                                AppRoutePaths.brandProductsFromCard(
                                  brandName: p.brandName,
                                  brandId: p.brandId,
                                ),
                              );
                            }
                          : null,
                      discountPercent: p.discountPercentage,
                      saleEndDate: p.saleEndDate,
                      isWishlisted: isWishlisted,
                      canAddToCart: p.inStock && p.effectivePrice > 0,
                      cartQty: cQty,
                      onIncrement: p.requiresOptionSelection
                          ? null
                          : () => ref
                                .read(cartControllerProvider.notifier)
                                .increment(cKey),
                      onDecrement: p.requiresOptionSelection
                          ? null
                          : () => ref
                                .read(cartControllerProvider.notifier)
                                .decrement(cKey),
                      showAddToCartSuccessAlert: false,
                      onTap: () => context.push('/product/${p.id}'),
                      onShare: () async {
                        await ShareService.instance.shareProductById(
                          productId: p.id,
                          name: p.name,
                          priceText: CurrencyFormatter.formatAmount(
                            p.effectivePrice,
                          ),
                        );
                      },
                      onComment: () async {
                        if (!ref.read(appSessionProvider).isLoggedIn) {
                          await LexiAlert.info(
                            context,
                            text: context.l10n.productLoginToComment,
                          );
                          return;
                        }
                        if (!context.mounted) return;
                        context.push('/product/${p.id}?focus=reviews');
                      },
                      wishlistCount: p.wishlistCount,
                      onWishlistToggle: () async {
                        await ref
                            .read(wishlistControllerProvider.notifier)
                            .toggle(p.id, product: p);
                      },
                      onAddToCart: () async {
                        await handleProductCardAddToCart(
                          context: context,
                          ref: ref,
                          product: p,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: LexiSpacing.s24),
          ],
        );
      },
      error: (e, s) => const SizedBox.shrink(),
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s12),
            child: Text(context.l10n.pickedForYou, style: LexiTypography.h3),
          ),
          const SizedBox(height: LexiSpacing.s12),
          LexiHorizontalStripSkeleton(
            height: ProductCard.resolveProductCardExtent(
              viewportWidth: MediaQuery.sizeOf(context).width,
              columns: 2,
            ),
            itemWidth: 206,
          ),
          const SizedBox(height: LexiSpacing.s24),
        ],
      ),
    );
  }
}

class AITrendingSection extends ConsumerWidget {
  const AITrendingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(trendingProductsProvider);

    return asyncData.when(
      data: (products) {
        if (products.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s12),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_fire_department,
                    color: LexiColors.error,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(context.l10n.searchTrending, style: LexiTypography.h3),
                ],
              ),
            ),
            const SizedBox(height: LexiSpacing.s12),
            SizedBox(
              height: ProductCard.resolveProductCardExtent(
                viewportWidth: MediaQuery.sizeOf(context).width,
                columns: 2,
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: LexiSpacing.s12,
                ),
                itemCount: products.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: LexiSpacing.s12),
                itemBuilder: (context, index) {
                  final p = products[index];
                  final wishlistIds = ref.watch(wishlistIdsProvider);
                  final isWishlisted = wishlistIds.contains(p.id);
                  final cItems =
                      ref.watch(cartControllerProvider).valueOrNull?.items ??
                      const <CartItem>[];
                  final cKey = '${p.id}';
                  final cQty = p.requiresOptionSelection
                      ? 0
                      : cItems
                                .where((e) => e.cartKey == cKey)
                                .firstOrNull
                                ?.qty ??
                            0;

                  return SizedBox(
                    width: 206,
                    child: ProductCard(
                      productId: p.id,
                      density: ProductCardDensity.compact,
                      heroTag: 'ai-trending-${p.id}',
                      name: p.name,
                      descriptionSnippet: p.shortDescription.isNotEmpty
                          ? p.shortDescription
                          : p.description,
                      price: CurrencyFormatter.formatAmount(p.effectivePrice),
                      oldPrice: p.hasDiscount
                          ? CurrencyFormatter.formatAmount(p.regularPrice)
                          : null,
                      imageUrls: p.effectiveCardImages,
                      rating: p.rating,
                      reviewsCount: p.reviewsCount,
                      brandName: p.brandName,
                      onBrandTap: p.brandName.trim().isNotEmpty
                          ? () {
                              context.push(
                                AppRoutePaths.brandProductsFromCard(
                                  brandName: p.brandName,
                                  brandId: p.brandId,
                                ),
                              );
                            }
                          : null,
                      discountPercent: p.discountPercentage,
                      saleEndDate: p.saleEndDate,
                      isWishlisted: isWishlisted,
                      canAddToCart: p.inStock && p.effectivePrice > 0,
                      cartQty: cQty,
                      onIncrement: p.requiresOptionSelection
                          ? null
                          : () => ref
                                .read(cartControllerProvider.notifier)
                                .increment(cKey),
                      onDecrement: p.requiresOptionSelection
                          ? null
                          : () => ref
                                .read(cartControllerProvider.notifier)
                                .decrement(cKey),
                      showAddToCartSuccessAlert: false,
                      onTap: () => context.push('/product/${p.id}'),
                      onShare: () async {
                        await ShareService.instance.shareProductById(
                          productId: p.id,
                          name: p.name,
                          priceText: CurrencyFormatter.formatAmount(
                            p.effectivePrice,
                          ),
                        );
                      },
                      onComment: () async {
                        if (!ref.read(appSessionProvider).isLoggedIn) {
                          await LexiAlert.info(
                            context,
                            text: context.l10n.productLoginToComment,
                          );
                          return;
                        }
                        if (!context.mounted) return;
                        context.push('/product/${p.id}?focus=reviews');
                      },
                      wishlistCount: p.wishlistCount,
                      onWishlistToggle: () async {
                        await ref
                            .read(wishlistControllerProvider.notifier)
                            .toggle(p.id, product: p);
                      },
                      onAddToCart: () async {
                        await handleProductCardAddToCart(
                          context: context,
                          ref: ref,
                          product: p,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: LexiSpacing.s24),
          ],
        );
      },
      error: (e, s) => const SizedBox.shrink(),
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s12),
            child: Row(
              children: [
                const Icon(
                  Icons.local_fire_department,
                  color: LexiColors.error,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(context.l10n.searchTrending, style: LexiTypography.h3),
              ],
            ),
          ),
          const SizedBox(height: LexiSpacing.s12),
          LexiHorizontalStripSkeleton(
            height: ProductCard.resolveProductCardExtent(
              viewportWidth: MediaQuery.sizeOf(context).width,
              columns: 2,
            ),
            itemWidth: 206,
          ),
          const SizedBox(height: LexiSpacing.s24),
        ],
      ),
    );
  }
}
