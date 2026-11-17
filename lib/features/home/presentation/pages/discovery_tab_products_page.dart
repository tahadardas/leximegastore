import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/session/app_session.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../shared/services/share_service.dart';
import '../../../../shared/ui/lexi_alert.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../../../../shared/widgets/lexi_ui/lexi_grid_skeleton.dart';
import '../../../../shared/widgets/product_card.dart';
import '../../../../shared/widgets/product_card_skeleton.dart';
import '../../../../ui/widgets/offline_banner.dart';
import '../../../../ui/widgets/lexi_safe_bottom.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../cart/presentation/utils/product_cart_actions.dart';
import '../../../product/domain/entities/product_entity.dart';
import '../../../product/presentation/controllers/paginated_products_controller.dart';
import '../../../wishlist/presentation/controllers/wishlist_controller.dart';
import '../controllers/discovery_tab_products_controller.dart';
import '../../../../l10n/l10n.dart';

class DiscoveryTabProductsPage extends ConsumerStatefulWidget {
  final int tabId;
  final String title;
  final String tabKey;

  const DiscoveryTabProductsPage({
    super.key,
    required this.tabId,
    required this.title,
    this.tabKey = '',
  });

  @override
  ConsumerState<DiscoveryTabProductsPage> createState() =>
      _DiscoveryTabProductsPageState();
}

class _DiscoveryTabProductsPageState
    extends ConsumerState<DiscoveryTabProductsPage> {
  final ScrollController _scrollController = ScrollController();
  static const double _paginationThreshold = 200;
  static const int _nextPageSkeletonCount = 4;

  DiscoveryTabProductsQuery get _query =>
      DiscoveryTabProductsQuery(tabId: widget.tabId, key: widget.tabKey);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= _paginationThreshold) {
      ref
          .read(discoveryTabProductsControllerProvider(_query).notifier)
          .loadNext();
    }
  }

  Future<void> _refreshProducts() async {
    await ref
        .read(discoveryTabProductsControllerProvider(_query).notifier)
        .loadInitial(forceRefresh: true);
  }

  int _resolveProductGridColumns(double width) {
    if (width >= 720) return 4;
    if (width >= 430) return 3;
    return 2;
  }

  ProductCardDensity _resolveProductCardDensity(int columns) {
    return columns >= 3 ? ProductCardDensity.mini : ProductCardDensity.compact;
  }

  Widget _buildProductsBody({
    required PaginatedProductsState state,
    required Set<int> wishlistIds,
    required List<CartItem> cartItems,
  }) {
    if (state.isLoadingInitial && state.items.isEmpty) {
      return const LexiGridSkeleton();
    }

    if (state.errorInitial != null && state.items.isEmpty) {
      return ErrorState(
        message: context.l10n.productsLoadError,
        error: state.errorInitial!,
        technicalDetails: 'source: discovery/tab-products',
        onRetry: _refreshProducts,
      );
    }

    if (state.items.isEmpty) {
      return _DiscoveryTabEmptyState(onRefresh: _refreshProducts);
    }

    final itemCount =
        state.items.length + (state.isLoadingNext ? _nextPageSkeletonCount : 0);

    Future<void> onOpenBrand(ProductEntity product) async {
      if (product.brandName.trim().isEmpty) return;
      context.push(
        AppRoutePaths.brandProductsFromCard(
          brandName: product.brandName,
          brandId: product.brandId,
        ),
      );
    }

    Future<void> onShareProduct(ProductEntity product) async {
      await ShareService.instance.shareProductById(
        productId: product.id,
        name: product.name,
        priceText: CurrencyFormatter.formatAmountOrUnavailable(
          product.effectivePrice,
        ),
      );
    }

    Future<void> onCommentProduct(ProductEntity product) async {
      final isLoggedIn = ref.read(appSessionProvider).isLoggedIn;
      if (!isLoggedIn) {
        await LexiAlert.info(context, text: context.l10n.productLoginToComment);
        return;
      }
      if (!context.mounted) return;
      context.push('/product/${product.id}?focus=reviews');
    }

    Future<void> onAddProductToCart(ProductEntity product) async {
      await handleProductCardAddToCart(
        context: context,
        ref: ref,
        product: product,
      );
    }

    return RefreshIndicator(
      color: LexiColors.brandPrimary,
      onRefresh: _refreshProducts,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = _resolveProductGridColumns(constraints.maxWidth);
          final density = _resolveProductCardDensity(columns);

          return GridView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: LexiLayout.scrollPadding(
              context,
              start: LexiSpacing.md,
              top: LexiSpacing.md,
              end: LexiSpacing.md,
              bottom: 20,
            ),
            itemCount: itemCount,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: ProductCard.resolveProductCardExtent(
                viewportWidth: constraints.maxWidth,
                columns: columns,
              ),
            ),
            itemBuilder: (context, index) {
              if (index >= state.items.length) {
                return ProductCardSkeleton(density: density);
              }
              final product = state.items[index];
              final cKey = '${product.id}';
              final cQty = product.requiresOptionSelection
                  ? 0
                  : cartItems
                            .where((e) => e.cartKey == cKey)
                            .firstOrNull
                            ?.qty ??
                        0;
              return ProductCard(
                requiresOptionSelection: product.requiresOptionSelection,
                productId: product.id,
                density: density,
                heroTag: 'discovery-grid-${product.id}',
                name: product.name,
                descriptionSnippet: product.shortDescription.isNotEmpty
                    ? product.shortDescription
                    : product.description,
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
                onBrandTap: product.brandName.trim().isNotEmpty
                    ? () => onOpenBrand(product)
                    : null,
                badgeText: product.hasDiscount
                    ? context.l10n.productDiscountPercent(
                        product.discountPercentage,
                      )
                    : null,
                isWishlisted: wishlistIds.contains(product.id),
                canAddToCart: product.inStock && product.effectivePrice > 0,
                cartQty: cQty,
                onIncrement: product.requiresOptionSelection
                    ? null
                    : () => ref
                          .read(cartControllerProvider.notifier)
                          .increment(cKey),
                onDecrement: product.requiresOptionSelection
                    ? null
                    : () => ref
                          .read(cartControllerProvider.notifier)
                          .decrement(cKey),
                onTap: () => context.push('/product/${product.id}'),
                onWishlistToggle: () async {
                  await ref
                      .read(wishlistControllerProvider.notifier)
                      .toggle(product.id, product: product);
                },
                onAddToCart: () => onAddProductToCart(product),
                onShare: () => onShareProduct(product),
                onComment: () => onCommentProduct(product),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(
      discoveryTabProductsControllerProvider(_query),
    );
    final wishlistIds = ref.watch(wishlistIdsProvider);
    final cartItems =
        ref.watch(cartControllerProvider).valueOrNull?.items ??
        const <CartItem>[];

    return Scaffold(
      backgroundColor: LexiColors.neutral100,
      appBar: LexiAppBar(
        title: widget.title,
        actions: [
          IconButton(
            tooltip: context.l10n.commonShare,
            icon: const Icon(Icons.share_rounded),
            onPressed: () => ShareService.instance.shareDiscoveryTab(
              tabId: widget.tabId,
              title: widget.title,
              key: widget.tabKey,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          OfflineBanner(onRetry: _refreshProducts),
          Expanded(
            child: _buildProductsBody(
              state: productsState,
              wishlistIds: wishlistIds,
              cartItems: cartItems,
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoveryTabEmptyState extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const _DiscoveryTabEmptyState({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: LexiSpacing.xl,
          vertical: LexiSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: LexiColors.neutral500,
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.productsEmpty,
              textAlign: TextAlign.center,
              style: LexiTypography.title.copyWith(
                fontWeight: FontWeight.w900,
                color: LexiColors.darkBlack,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.productsEmptySectionSoon,
              textAlign: TextAlign.center,
              style: LexiTypography.body.copyWith(color: LexiColors.neutral600),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => unawaited(onRefresh()),
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.commonRefresh),
            ),
          ],
        ),
      ),
    );
  }
}
