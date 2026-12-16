import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import '../../../../app/theme/lexi_theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/lexi_ui/lexi_app_bar.dart';
import '../../../../l10n/l10n.dart';

class PendingOrdersPage extends StatelessWidget {
  final String? orderId;

  const PendingOrdersPage({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    final hasOrderId = orderId != null && orderId!.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: LexiColors.lightGray,
      appBar: LexiAppBar(title: context.l10n.pendingOrdersTitle),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(LexiSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(LexiSpacing.lg),
                decoration: BoxDecoration(
                  color: LexiColors.surface,
                  borderRadius: BorderRadius.circular(LexiRadius.lg),
                  border: Border.all(color: LexiColors.outline),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.history,
                      size: 60,
                      color: LexiColors.primary,
                    ),
                    const SizedBox(height: LexiSpacing.md),
                    Text(
                      context.l10n.pendingOrderSent,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: LexiColors.black,
                      ),
                    ),
                    const SizedBox(height: LexiSpacing.sm),
                    if (hasOrderId)
                      Text(
                        context.l10n.orderSuccessNumber(orderId!.trim()),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: LexiColors.secondaryText,
                        ),
                      ),
                    const SizedBox(height: LexiSpacing.md),
                    Text(
                      context.l10n.pendingOrderInfo,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: LexiColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: LexiSpacing.sm),
                    Text(
                      context.l10n.pendingOrderNotify,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: LexiColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: LexiSpacing.lg),
              AppButton(
                label: context.l10n.pendingOrderViewStatus,
                icon: Icons.visibility_outlined,
                onPressed: () {
                  final id = orderId?.trim();
                  if (id != null && id.isNotEmpty) {
                    context.go('/orders/status?order_number=$id');
                    return;
                  }
                  context.go('/track-order');
                },
              ),
              const SizedBox(height: LexiSpacing.md),
              AppButton(
                label: context.l10n.commonBackToHome,
                type: AppButtonType.secondary,
                icon: Icons.home_outlined,
                onPressed: () => context.go('/'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
