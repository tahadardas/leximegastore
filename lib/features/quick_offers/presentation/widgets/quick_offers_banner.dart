import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../shared/widgets/lexi_network_image.dart';
import '../../../quick_offers/presentation/controllers/quick_offers_controller.dart';
import '../../data/models/quick_offer_model.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/l10n_global.dart';

class QuickOffersBanner extends ConsumerStatefulWidget {
  const QuickOffersBanner({super.key});

  @override
  ConsumerState<QuickOffersBanner> createState() => _QuickOffersBannerState();
}

class _QuickOffersBannerState extends ConsumerState<QuickOffersBanner> {
  Timer? _countdownTimer;
  Timer? _versionRefreshTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
    _versionRefreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) {
        return;
      }
      unawaited(
        ref
            .read(activeQuickOffersRefreshControllerProvider)
            .refreshIfVersionChanged(),
      );
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _versionRefreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final offersAsync = ref.watch(activeQuickOffersStateProvider);

    return offersAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (offersState) {
        if (offersState.isStale &&
            DateTime.now().difference(offersState.fetchedAt) >
                const Duration(seconds: 60)) {
          return const SizedBox.shrink();
        }

        final now = DateTime.now().toUtc();
        final active = offersState.data
            .where(
              (offer) =>
                  offer.isActive &&
                  offer.status == 'active' &&
                  offer.endsAt.isAfter(now) &&
                  offer.isCurrentlyActive,
            )
            .toList(growable: false);

        if (active.isEmpty) {
          return const SizedBox.shrink();
        }

        active.sort((a, b) {
          final priority = b.priority.compareTo(a.priority);
          if (priority != 0) {
            return priority;
          }
          return a.endsAt.compareTo(b.endsAt);
        });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                LexiSpacing.s12,
                LexiSpacing.s8,
                LexiSpacing.s12,
                6,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.flash_on_rounded,
                    color: LexiColors.primaryYellow,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    context.l10n.quickOffersTitle,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: LexiColors.brandBlack,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 214,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: LexiSpacing.s12,
                ),
                itemCount: active.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  return _QuickOfferHomeCard(offer: active[index]);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _QuickOfferHomeCard extends StatelessWidget {
  final QuickOfferModel offer;

  const _QuickOfferHomeCard({required this.offer});

  @override
  Widget build(BuildContext context) {
    final discountPercent = offer.discountPercent;
    final hasDiscount = discountPercent > 0;
    final remaining = offer.endsAt.difference(DateTime.now().toUtc());
    final isEndingSoon = remaining.inMinutes < 60;
    final salePrice = CurrencyFormatter.formatAmount(offer.salePrice);
    final regularPrice = CurrencyFormatter.formatAmount(offer.regularPrice);

    return SizedBox(
      width: 172,
      child: Material(
        color: LexiColors.white,
        borderRadius: BorderRadius.circular(LexiRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.pushNamedIfNotCurrent(
            AppRouteNames.product,
            pathParameters: {'id': '${offer.productId}'},
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(LexiRadius.md),
              border: Border.all(
                color: isEndingSoon
                    ? LexiColors.discountRed.withValues(alpha: 0.36)
                    : LexiColors.brandPrimary.withValues(alpha: 0.34),
              ),
              boxShadow: LexiShadows.cardLow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 102,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ColoredBox(
                          color: LexiColors.neutral50,
                          child: Padding(
                            padding: const EdgeInsets.all(LexiSpacing.s8),
                            child: LexiNetworkImage(
                              imageUrl: offer.imageUrl,
                              fit: BoxFit.contain,
                              errorWidget: const _OfferImageFallback(),
                            ),
                          ),
                        ),
                      ),
                      if (hasDiscount)
                        PositionedDirectional(
                          top: LexiSpacing.s8,
                          end: LexiSpacing.s8,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: LexiColors.discountRed,
                              borderRadius: BorderRadius.circular(
                                LexiRadius.button,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Text(
                                context.l10n.productDiscountPercent(
                                  discountPercent.toStringAsFixed(0),
                                ),
                                style: const TextStyle(
                                  color: LexiColors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  height: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 10, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          offer.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.start,
                          textDirection: Directionality.of(context),
                          style: const TextStyle(
                            color: LexiColors.brandBlack,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            height: 1.18,
                          ),
                        ),
                        const Spacer(),
                        Directionality(
                          textDirection: Directionality.of(context),
                          child: Row(
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(
                                    salePrice,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: LexiColors.discountRed,
                                    ),
                                  ),
                                ),
                              ),
                              if (hasDiscount) ...[
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    regularPrice,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: LexiColors.neutral500,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 7),
                        _CountdownTimer(remaining: remaining),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountdownTimer extends StatelessWidget {
  final Duration? remaining;

  const _CountdownTimer({this.remaining});

  String _formatDuration(Duration d) {
    if (d.isNegative) {
      return appL10n.quickOffersEnded;
    }
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60);
    final secs = d.inSeconds.remainder(60);
    if (hours > 0) {
      final isArabic = appL10n.localeName == 'ar';
      final hourUnit = isArabic ? appL10n.h : 'h';
      final minUnit = isArabic ? appL10n.m : 'm';
      return '$hours$hourUnit ${mins.toString().padLeft(2, '0')}$minUnit';
    }
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (remaining == null) {
      return const SizedBox.shrink();
    }
    final isUrgent = remaining!.inMinutes < 30;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isUrgent
            ? LexiColors.discountRed.withValues(alpha: 0.08)
            : LexiColors.neutral100,
        borderRadius: BorderRadius.circular(LexiRadius.button),
        border: Border.all(
          color: isUrgent
              ? LexiColors.discountRed.withValues(alpha: 0.22)
              : LexiColors.neutral200,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 13,
              color: isUrgent ? LexiColors.discountRed : LexiColors.neutral600,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                context.l10n.quickOffersEndsIn(_formatDuration(remaining!)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: Directionality.of(context),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: isUrgent
                      ? LexiColors.discountRed
                      : LexiColors.neutral700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfferImageFallback extends StatelessWidget {
  const _OfferImageFallback();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.local_offer_outlined,
        color: LexiColors.neutral400,
        size: 34,
      ),
    );
  }
}
