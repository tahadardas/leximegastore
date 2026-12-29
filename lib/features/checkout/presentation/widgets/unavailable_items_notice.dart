import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../../../l10n/l10n.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../controllers/checkout_controller.dart';

/// Names the cart lines the store no longer sells and removes them one by one.
/// Checks the cart each time its screen comes into view, and shows nothing when
/// there is nothing to remove.
class UnavailableItemsNotice extends ConsumerStatefulWidget {
  const UnavailableItemsNotice({super.key});

  @override
  ConsumerState<UnavailableItemsNotice> createState() =>
      _UnavailableItemsNoticeState();
}

class _UnavailableItemsNoticeState
    extends ConsumerState<UnavailableItemsNotice> {
  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // False while this screen sits in a hidden tab.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(checkoutControllerProvider.notifier).checkAvailability();
        }
      });
    }
    _visible = visible;
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(unavailableCartItemsProvider);
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(LexiSpacing.sm),
      margin: const EdgeInsets.only(bottom: LexiSpacing.md),
      decoration: BoxDecoration(
        color: LexiColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(LexiRadius.sm),
        border: Border.all(color: LexiColors.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.cartUnavailableTitle,
            style: LexiTypography.h3.copyWith(color: LexiColors.error),
          ),
          const SizedBox(height: LexiSpacing.xs),
          Text(l10n.cartUnavailableBody),
          for (final item in items)
            Row(
              children: [
                Expanded(
                  child: Text(
                    [
                      item.name,
                      if ((item.variationLabel ?? '').isNotEmpty)
                        item.variationLabel!,
                    ].join(' — '),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => ref
                      .read(cartControllerProvider.notifier)
                      .removeItem(item.cartKey),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.cartUnavailableRemove),
                  style: TextButton.styleFrom(
                    foregroundColor: LexiColors.error,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
