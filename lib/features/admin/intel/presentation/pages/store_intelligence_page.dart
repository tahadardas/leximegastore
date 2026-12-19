import '../../../../../l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quickalert/quickalert.dart';

import '../../../../../core/errors/user_friendly_errors.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../../../design_system/lexi_tokens.dart';
import '../../../../../design_system/lexi_typography.dart';
import '../../../../../shared/widgets/lexi_network_image.dart';
import '../controllers/admin_intel_controller.dart';
import '../../domain/entities/admin_intel_models.dart';

class StoreIntelligencePage extends ConsumerStatefulWidget {
  const StoreIntelligencePage({super.key});

  @override
  ConsumerState<StoreIntelligencePage> createState() =>
      _StoreIntelligencePageState();
}

class _StoreIntelligencePageState extends ConsumerState<StoreIntelligencePage> {
  Future<void> _refreshAll() {
    return ref.read(adminIntelRefreshControllerProvider.notifier).refreshAll();
  }

  Future<void> _createOfferDraft(AdminIntelOpportunity item) async {
    QuickAlert.show(
      context: context,
      type: QuickAlertType.loading,
      title: context.l10n.workingOnIt,
      text: context.l10n.creatingAFlashOfferDraft,
      barrierDismissible: false,
    );
    try {
      final result = await ref
          .read(adminIntelActionsControllerProvider)
          .createOfferDraftForProduct(
            productId: item.productId,
            productName: item.name,
          );
      if (!mounted) {
        return;
      }
      Navigator.of(context, rootNavigator: true).pop();
      await QuickAlert.show(
        context: context,
        type: QuickAlertType.success,
        title: context.l10n.done,
        text: result.message.isEmpty
            ? context.l10n.theOfferDraftWasCreatedAnd
            : result.message,
      );
      await _refreshAll();
    } catch (error) {
      if (!mounted) {
        return;
      }
      Navigator.of(context, rootNavigator: true).pop();
      await QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: context.l10n.couldNotComplete,
        text: UserFriendlyErrors.from(
          error,
          fallback: context.l10n.couldNotCreateTheOfferDraft,
        ),
      );
    }
  }

  Future<void> _pinProductToHome(int productId) async {
    final section = await _pickSection();
    if (section == null || !mounted) {
      return;
    }

    QuickAlert.show(
      context: context,
      type: QuickAlertType.loading,
      title: context.l10n.workingOnIt,
      text: context.l10n.pinningTheProductToTheHome,
      barrierDismissible: false,
    );
    try {
      final result = await ref
          .read(adminIntelActionsControllerProvider)
          .pinHome(productId: productId, section: section);
      if (!mounted) {
        return;
      }
      Navigator.of(context, rootNavigator: true).pop();
      await QuickAlert.show(
        context: context,
        type: QuickAlertType.success,
        title: context.l10n.done,
        text: result.message.isEmpty
            ? context.l10n.theProductWasPinnedToThe
            : result.message,
      );
      await _refreshAll();
    } catch (error) {
      if (!mounted) {
        return;
      }
      Navigator.of(context, rootNavigator: true).pop();
      await QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: context.l10n.couldNotComplete,
        text: UserFriendlyErrors.from(
          error,
          fallback: context.l10n.couldNotPinTheProductRight,
        ),
      );
    }
  }

  Future<String?> _pickSection() {
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(title: Text(context.l10n.chooseTheSectionToPinTo)),
              ListTile(
                leading: const Icon(Icons.flash_on, size: 16),
                title: Text(context.l10n.flashOffers),
                onTap: () => Navigator.of(context).pop('flash_deals'),
              ),
              ListTile(
                leading: const Icon(Icons.local_fire_department, size: 16),
                title: Text(context.l10n.trendingProducts),
                onTap: () => Navigator.of(context).pop('trending'),
              ),
              ListTile(
                leading: const Icon(Icons.emoji_events, size: 16),
                title: Text(context.l10n.bestSellers2),
                onTap: () => Navigator.of(context).pop('best_seller'),
              ),
              const SizedBox(height: LexiSpacing.sm),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 7,
      child: Scaffold(
        backgroundColor: LexiColors.neutral100,
        floatingActionButton: FloatingActionButton.small(
          heroTag: 'intel_refresh',
          onPressed: _refreshAll,
          child: const Icon(Icons.refresh, size: 16),
        ),
        body: Column(
          children: [
            Material(
              color: Theme.of(context).colorScheme.surface,
              child: TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: context.l10n.overview),
                  Tab(text: context.l10n.trendingProducts),
                  Tab(text: context.l10n.opportunities),
                  Tab(text: context.l10n.wishlist),
                  Tab(text: context.l10n.search),
                  Tab(text: context.l10n.suggestedBundles),
                  Tab(text: context.l10n.stockAlerts),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _OverviewTab(onRefresh: _refreshAll),
                  _TrendingTab(onRefresh: _refreshAll),
                  _OpportunitiesTab(
                    onRefresh: _refreshAll,
                    onCreateDraft: _createOfferDraft,
                    onPinHome: _pinProductToHome,
                  ),
                  _WishlistTab(onRefresh: _refreshAll),
                  _SearchTab(onRefresh: _refreshAll),
                  _BundlesTab(onRefresh: _refreshAll),
                  _StockAlertsTab(onRefresh: _refreshAll),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  final Future<void> Function() onRefresh;

  const _OverviewTab({required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRange = ref.watch(adminIntelOverviewRangeProvider);
    final overviewAsync = ref.watch(adminIntelOverviewProvider);
    final todayAsync = ref.watch(adminIntelOverviewByRangeProvider('today'));
    final weekAsync = ref.watch(adminIntelOverviewByRangeProvider('7d'));

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(LexiSpacing.md),
        children: [
          Wrap(
            spacing: LexiSpacing.sm,
            children: [
              _RangeChip(
                label: context.l10n.today,
                selected: selectedRange == 'today',
                onTap: () =>
                    ref.read(adminIntelOverviewRangeProvider.notifier).state =
                        'today',
              ),
              _RangeChip(
                label: context.l10n.last7Days,
                selected: selectedRange == '7d',
                onTap: () =>
                    ref.read(adminIntelOverviewRangeProvider.notifier).state =
                        '7d',
              ),
              _RangeChip(
                label: context.l10n.last30Days,
                selected: selectedRange == '30d',
                onTap: () =>
                    ref.read(adminIntelOverviewRangeProvider.notifier).state =
                        '30d',
              ),
            ],
          ),
          const SizedBox(height: LexiSpacing.md),
          overviewAsync.when(
            loading: () => const _LoadingCard(),
            error: (error, _) => _ErrorCard(
              message: UserFriendlyErrors.from(
                error,
                fallback: context.l10n.couldNotLoadThePerformanceIndicators,
              ),
            ),
            data: (overview) => Column(
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: LexiSpacing.sm,
                  mainAxisSpacing: LexiSpacing.sm,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.35,
                  children: [
                    _KpiCard(
                      title: context.l10n.sessions,
                      value: overview.sessions.toString(),
                      icon: Icons.people,
                      color: LexiColors.info,
                    ),
                    _KpiCard(
                      title: context.l10n.productViews,
                      value: overview.productViews.toString(),
                      icon: Icons.visibility,
                      color: LexiColors.textPrimary,
                    ),
                    _KpiCard(
                      title: context.l10n.addToCart2,
                      value: overview.addToCart.toString(),
                      icon: Icons.shopping_cart,
                      color: LexiColors.warning,
                    ),
                    _KpiCard(
                      title: context.l10n.checkoutStarted,
                      value: overview.checkoutStart.toString(),
                      icon: Icons.receipt,
                      color: LexiColors.info,
                    ),
                    _KpiCard(
                      title: context.l10n.purchases,
                      value: overview.purchases.toString(),
                      icon: Icons.receipt,
                      color: LexiColors.success,
                    ),
                    _KpiCard(
                      title: context.l10n.revenue,
                      value: CurrencyFormatter.formatAmount(overview.revenue),
                      icon: Icons.attach_money,
                      color: LexiColors.brandPrimary,
                    ),
                  ],
                ),
                const SizedBox(height: LexiSpacing.md),
                _RatePanel(overview: overview),
              ],
            ),
          ),
          const SizedBox(height: LexiSpacing.md),
          _ConversionCompareCard(todayAsync: todayAsync, weekAsync: weekAsync),
        ],
      ),
    );
  }
}

class _TrendingTab extends ConsumerWidget {
  final Future<void> Function() onRefresh;

  const _TrendingTab({required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRange = ref.watch(adminIntelTrendingRangeProvider);
    final async = ref.watch(adminIntelTrendingProvider);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(LexiSpacing.md),
        children: [
          Wrap(
            spacing: LexiSpacing.sm,
            children: [
              _RangeChip(
                label: context.l10n.last24Hours,
                selected: selectedRange == '24h',
                onTap: () =>
                    ref.read(adminIntelTrendingRangeProvider.notifier).state =
                        '24h',
              ),
              _RangeChip(
                label: context.l10n.last7Days,
                selected: selectedRange == '7d',
                onTap: () =>
                    ref.read(adminIntelTrendingRangeProvider.notifier).state =
                        '7d',
              ),
            ],
          ),
          const SizedBox(height: LexiSpacing.md),
          async.when(
            loading: () => const _LoadingCard(),
            error: (error, _) => _ErrorCard(
              message: UserFriendlyErrors.from(
                error,
                fallback: context.l10n.couldNotLoadTrendingProducts,
              ),
            ),
            data: (items) {
              if (items.isEmpty) {
                return _EmptyCard(
                  text: context.l10n.noTrendingDataInTheSelected,
                );
              }
              return Column(
                children: items
                    .map(
                      (item) => _ProductStatTile(
                        image: item.image,
                        title: item.name,
                        subtitle: context.l10n.viewsCartPurchases(
                          item.views,
                          item.addToCart,
                          item.purchases,
                        ),
                        trailing: context.l10n.score(
                          item.score,
                          CurrencyFormatter.formatAmount(item.price),
                        ),
                      ),
                    )
                    .toList(growable: false),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OpportunitiesTab extends ConsumerWidget {
  final Future<void> Function() onRefresh;
  final Future<void> Function(AdminIntelOpportunity item) onCreateDraft;
  final Future<void> Function(int productId) onPinHome;

  const _OpportunitiesTab({
    required this.onRefresh,
    required this.onCreateDraft,
    required this.onPinHome,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminIntelOpportunitiesProvider);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(LexiSpacing.md),
        children: [
          async.when(
            loading: () => const _LoadingCard(),
            error: (error, _) => _ErrorCard(
              message: UserFriendlyErrors.from(
                error,
                fallback: context.l10n.couldNotLoadTheOpportunities,
              ),
            ),
            data: (items) {
              if (items.isEmpty) {
                return _EmptyCard(
                  text: context.l10n.noCriticalOpportunitiesRightNow,
                );
              }
              return Column(
                children: items
                    .map((item) {
                      final conversionPercent = (item.conversionRate * 100)
                          .toStringAsFixed(2);
                      return Card(
                        color: LexiColors.surface,
                        margin: const EdgeInsets.only(bottom: LexiSpacing.sm),
                        child: Padding(
                          padding: const EdgeInsets.all(LexiSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ProductStatTile(
                                image: item.image,
                                title: item.name,
                                subtitle: context.l10n.viewsCartPurchases2(
                                  item.views,
                                  item.addToCart,
                                  item.purchases,
                                ),
                                trailing: context.l10n.conversion(
                                  conversionPercent,
                                  CurrencyFormatter.formatAmount(item.price),
                                ),
                              ),
                              const SizedBox(height: LexiSpacing.sm),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(LexiSpacing.sm),
                                decoration: BoxDecoration(
                                  color: LexiColors.neutral100,
                                  borderRadius: BorderRadius.circular(
                                    LexiRadius.sm,
                                  ),
                                ),
                                child: Text(
                                  item.suggestedActionAr,
                                  style: LexiTypography.bodyMd,
                                ),
                              ),
                              const SizedBox(height: LexiSpacing.sm),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => onCreateDraft(item),
                                      icon: const Icon(
                                        Icons.auto_fix_high,
                                        size: 14,
                                      ),
                                      label: Text(
                                        context.l10n.createFlashOffer,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: LexiSpacing.sm),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          onPinHome(item.productId),
                                      icon: const Icon(
                                        Icons.push_pin,
                                        size: 14,
                                      ),
                                      label: Text(context.l10n.pinToHomePage),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    })
                    .toList(growable: false),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WishlistTab extends ConsumerWidget {
  final Future<void> Function() onRefresh;

  const _WishlistTab({required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminIntelWishlistTopProvider);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(LexiSpacing.md),
        children: [
          async.when(
            loading: () => const _LoadingCard(),
            error: (error, _) => _ErrorCard(
              message: UserFriendlyErrors.from(
                error,
                fallback: context.l10n.couldNotLoadWishlistData,
              ),
            ),
            data: (items) {
              if (items.isEmpty) {
                return _EmptyCard(text: context.l10n.noWishlistDataYet);
              }
              return Column(
                children: items
                    .map(
                      (item) => _ProductStatTile(
                        image: item.image,
                        title: item.name,
                        subtitle: context.l10n.addedToWishlists(
                          item.favoritesCount,
                        ),
                        trailing: CurrencyFormatter.formatAmount(item.price),
                      ),
                    )
                    .toList(growable: false),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SearchTab extends ConsumerWidget {
  final Future<void> Function() onRefresh;

  const _SearchTab({required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminIntelSearchProvider);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(LexiSpacing.md),
        children: [
          async.when(
            loading: () => const _LoadingCard(),
            error: (error, _) => _ErrorCard(
              message: UserFriendlyErrors.from(
                error,
                fallback: context.l10n.couldNotLoadSearchAnalytics,
              ),
            ),
            data: (data) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(context.l10n.topSearches),
                const SizedBox(height: LexiSpacing.sm),
                if (data.topQueries.isEmpty)
                  _EmptyCard(text: context.l10n.noSearchDataYet)
                else
                  ...data.topQueries.map(
                    (item) => _SimpleStatTile(
                      title: item.query,
                      value: context.l10n.times(item.searches),
                      icon: Icons.search,
                    ),
                  ),
                const SizedBox(height: LexiSpacing.md),
                _SectionTitle(context.l10n.searchesWithNoResults),
                const SizedBox(height: LexiSpacing.sm),
                if (data.zeroResultQueries.isEmpty)
                  _EmptyCard(text: context.l10n.noSearchesWithoutResults)
                else
                  ...data.zeroResultQueries.map(
                    (item) => _SimpleStatTile(
                      title: item.query,
                      value: context.l10n.withoutResultsSearches(
                        item.zeroResults,
                        item.searches,
                      ),
                      icon: Icons.error,
                      iconColor: LexiColors.warning,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BundlesTab extends ConsumerWidget {
  final Future<void> Function() onRefresh;

  const _BundlesTab({required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(adminIntelSelectedBundleProductIdProvider);
    final trendingAsync = ref.watch(adminIntelTrendingProvider);
    final bundlesAsync = ref.watch(adminIntelBundlesProvider);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(LexiSpacing.md),
        children: [
          _SectionTitle(context.l10n.chooseAProductToAnalyzeBundles),
          const SizedBox(height: LexiSpacing.sm),
          trendingAsync.when(
            loading: () => const _LoadingCard(),
            error: (error, _) => _ErrorCard(
              message: UserFriendlyErrors.from(
                error,
                fallback: context.l10n.couldNotLoadTheSuggestedProducts,
              ),
            ),
            data: (items) {
              if (items.isEmpty) {
                return _EmptyCard(
                  text: context.l10n.noProductsAvailableForBundleAnalysis,
                );
              }
              return Wrap(
                spacing: LexiSpacing.sm,
                runSpacing: LexiSpacing.sm,
                children: items
                    .take(12)
                    .map((item) {
                      return ChoiceChip(
                        selected: selectedId == item.productId,
                        label: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onSelected: (_) {
                          ref
                              .read(adminIntelActionsControllerProvider)
                              .selectBundleProduct(item.productId);
                        },
                      );
                    })
                    .toList(growable: false),
              );
            },
          ),
          const SizedBox(height: LexiSpacing.md),
          bundlesAsync.when(
            loading: () => const _LoadingCard(),
            error: (error, _) => _ErrorCard(
              message: UserFriendlyErrors.from(
                error,
                fallback: context.l10n.couldNotLoadTheSuggestedBundles,
              ),
            ),
            data: (bundle) {
              if (bundle.productId <= 0) {
                return _EmptyCard(text: context.l10n.chooseAProductFirstToSee);
              }
              if (bundle.withProducts.isEmpty) {
                return _EmptyCard(
                  text: context.l10n.noSuggestedBundlesForThisProduct,
                );
              }
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(LexiSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.mainProduct(bundle.productName),
                        style: LexiTypography.bodyMd.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: LexiSpacing.sm),
                      ...bundle.withProducts.map(
                        (item) => _ProductStatTile(
                          image: item.image,
                          title: item.name,
                          subtitle: context.l10n.boughtTogetherTimes(
                            item.count,
                          ),
                          trailing: 'ID ${item.id}',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StockAlertsTab extends ConsumerWidget {
  final Future<void> Function() onRefresh;

  const _StockAlertsTab({required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminIntelStockAlertsProvider);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(LexiSpacing.md),
        children: [
          async.when(
            loading: () => const _LoadingCard(),
            error: (error, _) => _ErrorCard(
              message: UserFriendlyErrors.from(
                error,
                fallback: context.l10n.couldNotLoadStockAlerts,
              ),
            ),
            data: (data) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(context.l10n.outOfStock),
                const SizedBox(height: LexiSpacing.sm),
                if (data.outOfStock.isEmpty)
                  _EmptyCard(text: context.l10n.noProductsAreOutOfStock)
                else
                  ...data.outOfStock.map(
                    (item) => _ProductStatTile(
                      image: item.image,
                      title: item.name,
                      subtitle: context.l10n.stock(item.stockQty),
                      trailing: CurrencyFormatter.formatAmount(item.price),
                    ),
                  ),
                const SizedBox(height: LexiSpacing.md),
                _SectionTitle(context.l10n.lowStock),
                const SizedBox(height: LexiSpacing.sm),
                if (data.lowStock.isEmpty)
                  _EmptyCard(text: context.l10n.noProductsAreLowOnStock)
                else
                  ...data.lowStock.map(
                    (item) => _ProductStatTile(
                      image: item.image,
                      title: item.name,
                      subtitle: context.l10n.availableMinimum(
                        item.stockQty,
                        item.lowStockThreshold,
                      ),
                      trailing: CurrencyFormatter.formatAmount(item.price),
                    ),
                  ),
                const SizedBox(height: LexiSpacing.md),
                _SectionTitle(context.l10n.highDemandLowStock),
                const SizedBox(height: LexiSpacing.sm),
                if (data.highDemandLowStock.isEmpty)
                  _EmptyCard(text: context.l10n.noHighDemandLowStockCases)
                else
                  ...data.highDemandLowStock.map(
                    (item) => _ProductStatTile(
                      image: item.image,
                      title: item.name,
                      subtitle: context.l10n.msg7dayviewsavailable(
                        item.views7d,
                        item.stockQty,
                      ),
                      trailing: CurrencyFormatter.formatAmount(item.price),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConversionCompareCard extends StatelessWidget {
  final AsyncValue<AdminIntelOverview> todayAsync;
  final AsyncValue<AdminIntelOverview> weekAsync;

  const _ConversionCompareCard({
    required this.todayAsync,
    required this.weekAsync,
  });

  @override
  Widget build(BuildContext context) {
    final today = todayAsync.valueOrNull;
    final week = weekAsync.valueOrNull;
    if (today == null || week == null) {
      return const _LoadingCard();
    }

    final todayRate = today.conversionRate * 100;
    final weekRate = week.conversionRate * 100;
    final diff = todayRate - weekRate;
    final trendUp = diff >= 0;
    final diffText = diff.abs().toStringAsFixed(2);

    return Card(
      child: ListTile(
        leading: Icon(
          trendUp ? Icons.trending_up : Icons.trending_down,
          color: trendUp ? LexiColors.success : LexiColors.error,
          size: 16,
        ),
        title: Text(context.l10n.conversionTodayVsTheLast7),
        subtitle: Text(
          context.l10n.today7Days(
            todayRate.toStringAsFixed(2),
            weekRate.toStringAsFixed(2),
          ),
        ),
        trailing: Text(
          '${trendUp ? '+' : '-'}$diffText%',
          style: LexiTypography.bodyMd.copyWith(
            fontWeight: FontWeight.w700,
            color: trendUp ? LexiColors.success : LexiColors.error,
          ),
        ),
      ),
    );
  }
}

class _RatePanel extends StatelessWidget {
  final AdminIntelOverview overview;

  const _RatePanel({required this.overview});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LexiSpacing.sm),
        child: Column(
          children: [
            _SimpleStatTile(
              title: context.l10n.conversionRate,
              value: '${(overview.conversionRate * 100).toStringAsFixed(2)}%',
              icon: Icons.percent,
            ),
            _SimpleStatTile(
              title: context.l10n.addToCartRate,
              value: '${(overview.addToCartRate * 100).toStringAsFixed(2)}%',
              icon: Icons.add_shopping_cart,
            ),
            _SimpleStatTile(
              title: context.l10n.checkoutStartRate,
              value: '${(overview.checkoutRate * 100).toStringAsFixed(2)}%',
              icon: Icons.receipt,
            ),
            _SimpleStatTile(
              title: context.l10n.averageOrderValue,
              value: CurrencyFormatter.formatAmount(overview.avgOrderValue),
              icon: Icons.trending_up,
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LexiSpacing.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: LexiSpacing.xs),
            Text(
              value,
              style: LexiTypography.bodyMd.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LexiSpacing.xs),
            Text(
              title,
              style: LexiTypography.bodySm,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      label: Text(label),
      onSelected: (_) => onTap(),
    );
  }
}

class _ProductStatTile extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;
  final String trailing;

  const _ProductStatTile({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: LexiSpacing.sm),
      child: ListTile(
        contentPadding: const EdgeInsets.all(LexiSpacing.sm),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(LexiRadius.sm),
          child: SizedBox(
            width: 48,
            height: 48,
            child: LexiNetworkImage(imageUrl: image),
          ),
        ),
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: LexiTypography.bodyMd.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: LexiTypography.bodySm,
        ),
        trailing: SizedBox(
          width: 130,
          child: Text(
            trailing,
            textAlign: TextAlign.end,
            style: LexiTypography.bodySm.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

class _SimpleStatTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? iconColor;

  const _SimpleStatTile({
    required this.title,
    required this.value,
    required this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -2),
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 14, color: iconColor ?? LexiColors.textPrimary),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        value,
        style: LexiTypography.bodySm.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: LexiTypography.bodyMd.copyWith(fontWeight: FontWeight.w800),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(LexiSpacing.md),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String text;

  const _EmptyCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LexiSpacing.md),
        child: Center(child: Text(text, textAlign: TextAlign.center)),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;

  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: LexiColors.error.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(LexiSpacing.md),
        child: Text(
          message,
          style: LexiTypography.bodyMd.copyWith(color: LexiColors.error),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
