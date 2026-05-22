import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../quick_offers/presentation/controllers/quick_offers_controller.dart';
import '../../data/models/quick_offer_model.dart';

class QuickOffersBanner extends ConsumerStatefulWidget {
  const QuickOffersBanner({super.key});

  @override
  ConsumerState<QuickOffersBanner> createState() => _QuickOffersBannerState();
}

class _QuickOffersBannerState extends ConsumerState<QuickOffersBanner> {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final offersAsync = ref.watch(activeQuickOffersProvider);
    final offers = offersAsync.valueOrNull ?? const <QuickOfferModel>[];
    if (offers.isEmpty) {
      return const SizedBox.shrink();
    }

    final sorted = List<QuickOfferModel>.of(offers);
    sorted.sort((a, b) => a.startsAt.compareTo(b.startsAt));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: LexiSpacing.s12,
            vertical: LexiSpacing.s8,
          ),
          child: Row(
            children: [
              Icon(Icons.flash_on, color: LexiColors.primaryYellow, size: 20),
              const SizedBox(width: 6),
              Text(
                'عروض سريعة',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: LexiSpacing.s12),
            itemCount: sorted.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: LexiSpacing.s8),
            itemBuilder: (context, index) {
              return _QuickOfferCard(offer: sorted[index]);
            },
          ),
        ),
      ],
    );
  }
}

class _QuickOfferCard extends StatelessWidget {
  final QuickOfferModel offer;

  const _QuickOfferCard({required this.offer});

  @override
  Widget build(BuildContext context) {
    final discountPercent = offer.discountPercent;
    final hasDiscount = discountPercent > 0;
    final remaining = offer.isCurrentlyActive
        ? offer.endsAt.difference(DateTime.now())
        : null;
    final isEndingSoon = remaining != null && remaining.inMinutes < 60;

    return SizedBox(
      width: 220,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LexiSpacing.s8),
          side: BorderSide(
            color: isEndingSoon
                ? Colors.red.withValues(alpha: 0.4)
                : LexiColors.primaryYellow.withValues(alpha: 0.3),
          ),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          LexiColors.primaryYellow.withValues(alpha: 0.15),
                          Colors.white,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    padding: const EdgeInsets.all(LexiSpacing.s8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                offer.productName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                              Text(
                                  CurrencyFormatter.formatAmount(offer.salePrice),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                                  if (hasDiscount) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      CurrencyFormatter.formatAmount(offer.regularPrice),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                        decoration:
                                            TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (hasDiscount)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade600,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${discountPercent.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: LexiSpacing.s8,
                    vertical: LexiSpacing.s4,
                  ),
                  child: _CountdownTimer(remaining: remaining),
                ),
              ],
            ),
          ],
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
      return 'انتهى';
    }
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60);
    final secs = d.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${mins.toString().padLeft(2, '0')}m ${secs.toString().padLeft(2, '0')}s';
    }
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (remaining == null) {
      return const SizedBox.shrink();
    }
    final isUrgent = remaining!.inMinutes < 30;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.timer_outlined,
          size: 14,
          color: isUrgent ? Colors.red : Colors.grey.shade600,
        ),
        const SizedBox(width: 4),
        Text(
          _formatDuration(remaining!),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isUrgent ? Colors.red : Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
}
