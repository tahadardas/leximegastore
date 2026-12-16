import '../../../../../l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../../core/utils/currency_formatter.dart';
import '../../../../../design_system/lexi_tokens.dart';
import '../../../../../design_system/lexi_typography.dart';
import '../../../../../shared/widgets/lexi_countdown_timer.dart';
import '../../../../../shared/widgets/lexi_ui/lexi_ui.dart';
import '../../../../../ui/widgets/lexi_image.dart';
import '../../../../quick_offers/data/models/quick_offer_model.dart';
import '../../../../quick_offers/presentation/controllers/quick_offers_controller.dart';

class AdminFlashDealsPage extends ConsumerWidget {
  const AdminFlashDealsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dealsState = ref.watch(quickOffersControllerProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/admin/merch/deals/new'),
        child: const Icon(Icons.add_rounded),
      ),
      body: dealsState.when(
        data: (deals) => RefreshIndicator(
          onRefresh: () => ref
              .read(quickOffersControllerProvider.notifier)
              .refresh(forceRefresh: true),
          child: deals.isEmpty
              ? _BuildEmptyDeals(
                  onAdd: () => context.push('/admin/merch/deals/new'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(LexiSpacing.lg),
                  itemCount: deals.length,
                  itemBuilder: (context, index) {
                    final deal = deals[index];
                    return _DealCard(deal: deal);
                  },
                ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: LexiColors.error,
              ),
              const SizedBox(height: LexiSpacing.md),
              Text(context.l10n.somethingWentWrong(err)),
              LexiButton(
                label: context.l10n.retry,
                onPressed: () => ref
                    .read(quickOffersControllerProvider.notifier)
                    .refresh(forceRefresh: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum DealState { scheduled, active, expired, cancelled }

class _DealCard extends ConsumerStatefulWidget {
  final QuickOfferModel deal;

  const _DealCard({required this.deal});

  @override
  ConsumerState<_DealCard> createState() => _DealCardState();
}

class _DealCardState extends ConsumerState<_DealCard> {
  void _onStatusChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final deal = widget.deal;
    final now = DateTime.now();

    final DealState status;
    if (deal.status == 'cancelled') {
      status = DealState.cancelled;
    } else if (deal.endsAt.isBefore(now)) {
      status = DealState.expired;
    } else if (deal.startsAt.isAfter(now)) {
      status = DealState.scheduled;
    } else {
      status = DealState.active;
    }

    final Color badgeColor;
    final Color badgeTextColor;
    final String statusLabel;

    switch (status) {
      case DealState.cancelled:
        badgeColor = LexiColors.brandGrey.withValues(alpha: 0.12);
        badgeTextColor = LexiColors.brandGrey;
        statusLabel = context.l10n.orderStatusCancelled;
        break;
      case DealState.expired:
        badgeColor = LexiColors.brandGrey.withValues(alpha: 0.12);
        badgeTextColor = LexiColors.brandGrey;
        statusLabel = context.l10n.ended;
        break;
      case DealState.scheduled:
        badgeColor = Colors.orange.withValues(alpha: 0.12);
        badgeTextColor = Colors.orange.shade800;
        statusLabel = context.l10n.scheduled;
        break;
      case DealState.active:
        badgeColor = Colors.green.withValues(alpha: 0.12);
        badgeTextColor = Colors.green.shade800;
        statusLabel = context.l10n.liveNow;
        break;
    }

    return LexiCard(
      margin: const EdgeInsets.only(bottom: LexiSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (deal.imageUrl.isNotEmpty)
                LexiImage(
                  imageUrl: deal.imageUrl,
                  width: 60,
                  height: 60,
                  borderRadius: BorderRadius.circular(LexiSpacing.sm),
                ),
              const SizedBox(width: LexiSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            deal.productName,
                            style: LexiTypography.h4,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: LexiSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: LexiSpacing.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor,
                            borderRadius: BorderRadius.circular(LexiRadius.sm),
                          ),
                          child: Text(
                            statusLabel,
                            style: LexiTypography.caption.copyWith(
                              color: badgeTextColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: LexiSpacing.xs),
                    Wrap(
                      spacing: LexiSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          CurrencyFormatter.formatAmount(deal.salePrice),
                          style: LexiTypography.bodyBold.copyWith(
                            color: LexiColors.error,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatAmount(deal.regularPrice),
                          style: LexiTypography.bodySmall.copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: LexiSpacing.sm),
              if (status == DealState.active || status == DealState.scheduled)
                LexiButton(
                  label: context.l10n.commonCancel,
                  onPressed: () => _confirmCancel(context, ref),
                  variant: LexiButtonVariant.outline,
                  size: LexiButtonSize.small,
                ),
              if (status == DealState.cancelled)
                LexiButton(
                  label: context.l10n.activate,
                  onPressed: () => _confirmActivate(context, ref),
                  variant: LexiButtonVariant.outline,
                  size: LexiButtonSize.small,
                ),
            ],
          ),
          const Divider(height: LexiSpacing.xl),
          Wrap(
            spacing: LexiSpacing.md,
            runSpacing: LexiSpacing.sm,
            alignment: WrapAlignment.spaceBetween,
            children: [
              _InfoItem(
                icon: Icons.calendar_today_rounded,
                label: context.l10n.starts,
                value: intl.DateFormat(
                  'yyyy/MM/dd HH:mm',
                ).format(deal.startsAt),
              ),
              _InfoItem(
                icon: Icons.timer_outlined,
                label: context.l10n.ends,
                value: intl.DateFormat('yyyy/MM/dd HH:mm').format(deal.endsAt),
              ),
            ],
          ),
          if (status == DealState.expired || status == DealState.cancelled)
            Container(
              margin: const EdgeInsets.only(top: LexiSpacing.md),
              padding: const EdgeInsets.all(LexiSpacing.xs),
              width: double.infinity,
              decoration: BoxDecoration(
                color: LexiColors.error.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(LexiSpacing.xs),
              ),
              child: Text(
                status == DealState.expired
                    ? context.l10n.offerEnded
                    : context.l10n.offerCancelled,
                textAlign: TextAlign.center,
                style: const TextStyle(color: LexiColors.error, fontSize: 12),
              ),
            ),
          if (status == DealState.scheduled)
            Container(
              margin: const EdgeInsets.only(top: LexiSpacing.md),
              padding: const EdgeInsets.symmetric(
                horizontal: LexiSpacing.sm,
                vertical: LexiSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(LexiRadius.sm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.timer_rounded,
                    size: 16,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: LexiSpacing.xs),
                  Text(
                    context.l10n.startsIn,
                    style: LexiTypography.bodySmallBold.copyWith(
                      color: Colors.orange.shade800,
                    ),
                  ),
                  const SizedBox(width: LexiSpacing.xs),
                  LexiCountdownTimer(
                    endTime: deal.startsAt,
                    boxColor: Colors.orange.shade800,
                    onFinished: _onStatusChange,
                    textStyle: LexiTypography.caption.copyWith(
                      color: LexiColors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          if (status == DealState.active)
            Container(
              margin: const EdgeInsets.only(top: LexiSpacing.md),
              padding: const EdgeInsets.symmetric(
                horizontal: LexiSpacing.sm,
                vertical: LexiSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(LexiRadius.sm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.flash_on_rounded,
                    size: 16,
                    color: Colors.green,
                  ),
                  const SizedBox(width: LexiSpacing.xs),
                  Text(
                    context.l10n.liveNowEndsIn,
                    style: LexiTypography.bodySmallBold.copyWith(
                      color: Colors.green.shade800,
                    ),
                  ),
                  const SizedBox(width: LexiSpacing.xs),
                  LexiCountdownTimer(
                    endTime: deal.endsAt,
                    boxColor: Colors.green.shade800,
                    onFinished: _onStatusChange,
                    textStyle: LexiTypography.caption.copyWith(
                      color: LexiColors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _confirmCancel(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.cancelOffer),
        content: Text(context.l10n.cancelTheOfferOn(widget.deal.productName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.commonBack),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(quickOffersControllerProvider.notifier)
                  .cancelQuickOffer(widget.deal.id);
              Navigator.pop(context);
            },
            child: Text(
              context.l10n.yesCancel,
              style: TextStyle(color: LexiColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmActivate(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.activateOffer),
        content: Text(
          context.l10n.activateTheOfferOnAgain(widget.deal.productName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.commonBack),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(quickOffersControllerProvider.notifier)
                  .activateQuickOffer(widget.deal.id);
              Navigator.pop(context);
            },
            child: Text(
              context.l10n.yesActivate,
              style: TextStyle(color: LexiColors.brandPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: LexiColors.brandGrey),
        const SizedBox(width: LexiSpacing.xs),
        Text('$label: ', style: LexiTypography.bodySmall),
        Text(value, style: LexiTypography.bodySmallBold),
      ],
    );
  }
}

class _BuildEmptyDeals extends StatelessWidget {
  final VoidCallback onAdd;

  const _BuildEmptyDeals({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.flash_off_rounded,
            size: 64,
            color: LexiColors.brandGrey.withValues(alpha: 0.5),
          ),
          const SizedBox(height: LexiSpacing.lg),
          Text(context.l10n.thereAreNoOffersYet, style: LexiTypography.h4),
          const SizedBox(height: LexiSpacing.md),
          LexiButton(label: context.l10n.addNewOffer, onPressed: onAdd),
        ],
      ),
    );
  }
}
