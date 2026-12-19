import '../../../../design_system/lexi_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter/services.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/errors/arabic_error_mapper.dart';
import '../../../../core/utils/color_swatch_mapper.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/lexi_network_image.dart';
import '../../../../shared/widgets/lexi_ui/lexi_drawer.dart';
import '../../../../ui/lexi_design/lexi_colors.dart';
import '../../../../ui/lexi_design/lexi_radius.dart';
import '../../../../ui/lexi_design/lexi_shadows.dart';
import '../../../../ui/lexi_design/lexi_spacing.dart';
import '../../../../ui/lexi_design/lexi_typography.dart';
import '../../../../ui/widgets/lexi_safe_bottom.dart';
import '../../../shipping/presentation/controllers/shipping_controller.dart';
import '../../../shipping/domain/entities/shipping_settings.dart';
import '../../../checkout/presentation/controllers/checkout_controller.dart';
import '../../../checkout/presentation/widgets/unavailable_items_notice.dart';
import '../../domain/entities/cart_item.dart';
import '../controllers/cart_controller.dart';
import '../widgets/cart_ai_section.dart';
import '../../../../core/ai/ai_tracker.dart';
import '../../../../l10n/l10n.dart';

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});

  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  final TextEditingController _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartAsync = ref.watch(cartControllerProvider);

    return Scaffold(
      drawer: const LexiDrawer(),
      backgroundColor: LexiCommercialColors.background,
      appBar: AppBar(
        title: Text(context.l10n.cartTitle),
        actions: [
          cartAsync.whenOrNull(
                data: (cart) => cart.isNotEmpty
                    ? IconButton(
                        tooltip: context.l10n.cartClearAction,
                        onPressed: () => _confirmClear(context, ref),
                        icon: const Icon(Icons.delete_outline, size: 16),
                      )
                    : null,
              ) ??
              const SizedBox.shrink(),
          const SizedBox(width: 4),
        ],
      ),
      body: cartAsync.when(
        loading: () =>
            const _CartLoadingSkeleton(key: ValueKey('cart_loading')),
        error: (error, stackTrace) => ErrorState(
          key: const ValueKey('cart_error'),
          message: context.l10n.cartLoadError,
          onRetry: () => ref.invalidate(cartControllerProvider),
        ),
        data: (cart) {
          if (cart.isEmpty) {
            return const _EmptyCartCommercial(key: ValueKey('cart_empty'));
          }

          return SafeArea(
            child: Column(
              key: const ValueKey('cart_content'),
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: LexiCommercialSpacing.s12,
                  ),
                  child: UnavailableItemsNotice(),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      LexiCommercialSpacing.s12,
                      LexiCommercialSpacing.s12,
                      LexiCommercialSpacing.s12,
                      8,
                    ),
                    itemCount: cart.items.length + 1,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: LexiCommercialSpacing.s8),
                    itemBuilder: (context, index) {
                      if (index == cart.items.length) {
                        return const CartAISection();
                      }
                      final item = cart.items[index];
                      return _CartItemCard(item: item);
                    },
                  ),
                ),
                _CartCheckoutPanel(
                  cart: cart,
                  couponController: _couponController,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmClear(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.cartClearAction),
        content: Text(context.l10n.cartClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () {
              ref.read(cartControllerProvider.notifier).clearCart();
              Navigator.of(ctx).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: LexiCommercialColors.discountRed,
            ),
            child: Text(context.l10n.cartClearConfirmAction),
          ),
        ],
      ),
    );
  }
}

class _EmptyCartCommercial extends StatelessWidget {
  const _EmptyCartCommercial({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(LexiCommercialSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 116,
              height: 116,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: LexiCommercialColors.gray100,
                border: Border.all(color: LexiCommercialColors.gray200),
              ),
              child: Center(
                child: Icon(
                  Icons.shopping_cart,
                  size: 38,
                  color: LexiCommercialColors.gray500,
                ),
              ),
            ),
            const SizedBox(height: LexiCommercialSpacing.s16),
            Text(
              context.l10n.cartEmptyTitle,
              style: LexiCommercialTypography.h2,
            ),
            const SizedBox(height: LexiCommercialSpacing.s8),
            Text(
              context.l10n.cartEmptySubtitle,
              style: LexiCommercialTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: LexiCommercialSpacing.s16),
            SizedBox(
              width: 180,
              child: ElevatedButton.icon(
                onPressed: () => context.goNamedSafe(AppRouteNames.home),
                icon: const Icon(Icons.shopping_bag, size: 14),
                label: Text(context.l10n.cartStartShopping),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends ConsumerWidget {
  final CartItem item;

  const _CartItemCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey('cart-item-${item.cartKey}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(
          horizontal: LexiCommercialSpacing.s16,
        ),
        decoration: BoxDecoration(
          color: LexiCommercialColors.discountRed,
          borderRadius: BorderRadius.circular(LexiCommercialRadius.card),
        ),
        child: const Icon(
          Icons.delete_outline,
          color: LexiCommercialColors.white,
          size: 16,
        ),
      ),
      onDismissed: (_) {
        HapticFeedback.mediumImpact();
        ref.read(cartControllerProvider.notifier).removeItem(item.cartKey);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            lexiFloatingSnackBar(
              context,
              content: Text(context.l10n.cartItemRemoved),
              backgroundColor: LexiCommercialColors.darkBlack,
            ),
          );
      },
      child: Container(
        padding: const EdgeInsets.all(LexiCommercialSpacing.s12),
        decoration: BoxDecoration(
          color: LexiColors.surface,
          borderRadius: BorderRadius.circular(LexiCommercialRadius.card),
          boxShadow: LexiCommercialShadows.card,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(LexiCommercialRadius.button),
              child: Container(
                width: 84,
                height: 84,
                color: LexiCommercialColors.gray100,
                child: item.image.isNotEmpty
                    ? LexiNetworkImage(
                        imageUrl: item.image,
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                        errorWidget: Center(
                          child: Icon(
                            Icons.image,
                            size: 16,
                            color: LexiCommercialColors.gray500,
                          ),
                        ),
                      )
                    : Center(
                        child: Icon(
                          Icons.image,
                          size: 16,
                          color: LexiCommercialColors.gray500,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: LexiCommercialSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: LexiCommercialTypography.title,
                  ),
                  const SizedBox(height: LexiCommercialSpacing.s4),
                  if (item.variationLabel != null) ...[
                    Row(
                      children: [
                        if (ColorSwatchMapper.map(item.variationLabel!) !=
                            null) ...[
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: ColorSwatchMapper.map(
                                item.variationLabel!,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: LexiCommercialColors.gray300,
                                width: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          item.variationLabel!,
                          style: LexiCommercialTypography.caption.copyWith(
                            color: LexiCommercialColors.gray700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: LexiCommercialSpacing.s4),
                  ],
                  Text(
                    CurrencyFormatter.formatAmount(item.price),
                    style: LexiCommercialTypography.caption,
                  ),
                  const SizedBox(height: LexiCommercialSpacing.s12),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: LexiCommercialSpacing.s8,
                    runSpacing: LexiCommercialSpacing.s4,
                    children: [
                      _QtyStepper(item: item),
                      Text(
                        CurrencyFormatter.formatAmount(item.lineTotal),
                        style: LexiCommercialTypography.title.copyWith(
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => ref
                  .read(cartControllerProvider.notifier)
                  .removeItem(item.cartKey),
              tooltip: context.l10n.commonRemove,
              icon: const Icon(
                Icons.delete,
                size: 13,
                color: LexiCommercialColors.discountRed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyStepper extends ConsumerWidget {
  final CartItem item;

  const _QtyStepper({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: LexiCommercialColors.gray50,
        borderRadius: BorderRadius.circular(LexiCommercialRadius.full),
        border: Border.all(color: LexiCommercialColors.gray200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: item.qty > 1 ? Icons.remove : Icons.delete,
            iconColor: item.qty > 1
                ? LexiColors.textPrimary
                : LexiCommercialColors.discountRed,
            onTap: () => ref
                .read(cartControllerProvider.notifier)
                .decrement(item.cartKey),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 34),
            alignment: Alignment.center,
            child: Text('${item.qty}', style: LexiCommercialTypography.title),
          ),
          _StepperButton(
            icon: Icons.add,
            onTap: () => ref
                .read(cartControllerProvider.notifier)
                .increment(item.cartKey),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;

  const _StepperButton({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 30,
          height: 30,
          child: Center(
            child: Icon(
              icon,
              size: 11,
              color: iconColor ?? LexiColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _CartCheckoutPanel extends ConsumerWidget {
  final CartState cart;
  final TextEditingController couponController;

  const _CartCheckoutPanel({
    required this.cart,
    required this.couponController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shippingCostAsync = ref.watch(shippingCostProvider);
    final shippingSettingsAsync = ref.watch(shippingSettingsProvider);
    final shippingSettings =
        shippingSettingsAsync.valueOrNull ?? ShippingSettings.fallback();
    final selectedCity = ref.watch(selectedCityProvider);
    final shippingCost = shippingCostAsync.valueOrNull ?? 0.0;
    final total = cart.total + shippingCost;
    final canCheckout =
        !shippingCostAsync.isLoading &&
        ref.watch(unavailableCartItemsProvider).isEmpty;

    final eligibleSubtotal = shippingSettings.eligibleSubtotal(
      subtotalBeforeDiscount: cart.subtotal,
      subtotalAfterDiscount: cart.total,
    );
    final freeShippingThreshold = shippingSettings.freeShippingThreshold;
    final freeShippingProgress = freeShippingThreshold <= 0
        ? 0.0
        : (eligibleSubtotal / freeShippingThreshold).clamp(0, 1).toDouble();
    final missingForFreeShipping = (freeShippingThreshold - eligibleSubtotal)
        .clamp(0, double.infinity)
        .toDouble();

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        LexiCommercialSpacing.s12,
        LexiCommercialSpacing.s12,
        LexiCommercialSpacing.s12,
        LexiCommercialSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: LexiColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(LexiCommercialRadius.bottomSheet),
        ),
        boxShadow: LexiCommercialShadows.card,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (shippingSettings.freeShippingEnabled &&
                freeShippingThreshold > 0) ...[
              _FreeShippingBanner(
                progress: freeShippingProgress,
                missing: missingForFreeShipping,
                threshold: freeShippingThreshold,
                title: shippingSettings.bannerTitleAr,
                missingTemplate: shippingSettings.bannerMissingTemplateAr,
                successMessage: shippingSettings.bannerSuccessMessageAr,
              ),
              const SizedBox(height: LexiCommercialSpacing.s12),
            ],
            _CouponInput(controller: couponController),
            const SizedBox(height: LexiCommercialSpacing.s12),
            Container(
              padding: const EdgeInsets.all(LexiCommercialSpacing.s12),
              decoration: BoxDecoration(
                color: LexiCommercialColors.gray50,
                borderRadius: BorderRadius.circular(LexiCommercialRadius.card),
                border: Border.all(color: LexiCommercialColors.gray200),
              ),
              child: Column(
                children: [
                  _SummaryRow(
                    label: context.l10n.cartSubtotalItems(cart.totalQty),
                    value: CurrencyFormatter.formatAmount(cart.subtotal),
                  ),
                  if (cart.discountAmount > 0)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: LexiCommercialSpacing.s8,
                      ),
                      child: _SummaryRow(
                        label: context.l10n.cartDiscountValue,
                        value:
                            '- ${CurrencyFormatter.formatAmount(cart.discountAmount)}',
                        textColor: LexiCommercialColors.discountRed,
                      ),
                    ),
                  const SizedBox(height: LexiCommercialSpacing.s8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.commonShipping,
                        style: LexiCommercialTypography.body,
                      ),
                      if (shippingCostAsync.isLoading)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Text(
                          selectedCity == null
                              ? context.l10n.cartShippingAtCheckout
                              : CurrencyFormatter.formatAmount(shippingCost),
                          style: LexiCommercialTypography.body.copyWith(
                            color: LexiCommercialColors.successGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: LexiCommercialSpacing.s8,
                    ),
                    child: Divider(height: 1),
                  ),
                  _SummaryRow(
                    label: context.l10n.commonTotal,
                    value: CurrencyFormatter.formatAmount(total),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: LexiCommercialSpacing.s12),
            DecoratedBox(
              decoration: BoxDecoration(boxShadow: LexiCommercialShadows.cta),
              child: SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: canCheckout
                      ? () {
                          ref
                              .read(aiTrackerProvider)
                              .checkoutStart(total: total);
                          context.pushNamedIfNotCurrent(AppRouteNames.checkout);
                        }
                      : null,
                  icon: const Icon(Icons.arrow_back, size: 13),
                  label: Text(context.l10n.cartCheckout),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FreeShippingBanner extends StatelessWidget {
  final double progress;
  final double missing;
  final double threshold;
  final String title;
  final String missingTemplate;
  final String successMessage;

  const _FreeShippingBanner({
    required this.progress,
    required this.missing,
    required this.threshold,
    required this.title,
    required this.missingTemplate,
    required this.successMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(LexiCommercialSpacing.s12),
      decoration: BoxDecoration(
        color: LexiCommercialColors.gray50,
        borderRadius: BorderRadius.circular(LexiCommercialRadius.card),
        border: Border.all(color: LexiCommercialColors.gray200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$title ${CurrencyFormatter.formatAmount(threshold)}',
            style: LexiCommercialTypography.title.copyWith(fontSize: 13),
          ),
          const SizedBox(height: LexiCommercialSpacing.s8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: progress,
              color: LexiCommercialColors.successGreen,
              backgroundColor: LexiCommercialColors.gray200,
            ),
          ),
          const SizedBox(height: LexiCommercialSpacing.s8),
          Text(
            missing <= 0
                ? successMessage
                : missingTemplate.replaceAll(
                    '{amount}',
                    CurrencyFormatter.formatAmount(missing),
                  ),
            style: LexiCommercialTypography.caption,
          ),
        ],
      ),
    );
  }
}

class _CouponInput extends ConsumerWidget {
  final TextEditingController controller;

  const _CouponInput({required this.controller});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartControllerProvider);
    final isApplying = cartState.valueOrNull?.isCouponApplying ?? false;
    final appliedCoupon = cartState.valueOrNull?.appliedCoupon;

    if (appliedCoupon != null) {
      return Container(
        padding: const EdgeInsets.all(LexiCommercialSpacing.s12),
        decoration: BoxDecoration(
          color: LexiCommercialColors.successGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(LexiCommercialRadius.card),
          border: Border.all(color: LexiCommercialColors.successGreen),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle,
              size: 16,
              color: LexiCommercialColors.successGreen,
            ),
            const SizedBox(width: LexiCommercialSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.cartCouponApplied(appliedCoupon.code),
                    style: LexiCommercialTypography.title.copyWith(
                      color: LexiCommercialColors.successGreen,
                    ),
                  ),
                  if (appliedCoupon.description != null)
                    Text(
                      appliedCoupon.description!,
                      style: LexiCommercialTypography.caption.copyWith(
                        color: LexiCommercialColors.successGreen,
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                ref.read(cartControllerProvider.notifier).removeCoupon();
                controller.clear();
              },
              icon: const Icon(
                Icons.close,
                size: 16,
                color: LexiCommercialColors.discountRed,
              ),
              tooltip: context.l10n.cartCouponRemove,
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            textInputAction: TextInputAction.done,
            enabled: !isApplying,
            decoration: InputDecoration(
              hintText: context.l10n.cartCouponHint,
              prefixIcon: Padding(
                padding: EdgeInsets.only(top: 14),
                child: Icon(
                  Icons.confirmation_num,
                  size: 14,
                  color: LexiCommercialColors.gray500,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: LexiCommercialSpacing.s8),
        SizedBox(
          width: 100,
          height: 46,
          child: ElevatedButton(
            onPressed: isApplying
                ? null
                : () async {
                    final code = controller.text.trim();
                    if (code.isEmpty) return;

                    FocusScope.of(context).unfocus();
                    try {
                      await ref
                          .read(cartControllerProvider.notifier)
                          .applyCoupon(code);

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          lexiFloatingSnackBar(
                            context,
                            content: Text(context.l10n.cartCouponSuccess),
                            backgroundColor: LexiCommercialColors.successGreen,
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        final message = ArabicErrorMapper.map(
                          e,
                          fallback: context.l10n.cartCouponError,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          lexiFloatingSnackBar(
                            context,
                            content: Text(message),
                            backgroundColor: LexiCommercialColors.discountRed,
                          ),
                        );
                      }
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: LexiCommercialColors.darkBlack,
              foregroundColor: LexiCommercialColors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: LexiCommercialSpacing.s12,
              ),
            ),
            child: isApplying
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(context.l10n.commonApply),
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? textColor;
  final bool bold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final style =
        (bold ? LexiCommercialTypography.h3 : LexiCommercialTypography.body)
            .copyWith(color: textColor);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}

class _CartLoadingSkeleton extends StatelessWidget {
  const _CartLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(LexiCommercialSpacing.s12),
      children: [
        ...List.generate(4, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: LexiCommercialSpacing.s8),
            child: Container(
              key: ValueKey('skeleton_item_$index'),
              height: 116,
              decoration: BoxDecoration(
                color: LexiCommercialColors.gray100,
                borderRadius: BorderRadius.circular(LexiCommercialRadius.card),
              ),
            ),
          );
        }),
        const SizedBox(height: LexiCommercialSpacing.s12),
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: LexiCommercialColors.gray100,
            borderRadius: BorderRadius.circular(LexiCommercialRadius.card),
          ),
        ),
      ],
    );
  }
}
