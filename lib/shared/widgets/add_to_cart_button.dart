import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/lexi_motion.dart';
import '../../design_system/lexi_tokens.dart';
import '../../l10n/l10n.dart';

enum AddToCartCounterMode { replaceButton, externalFullWidth }

/// A button that shows a cart icon when the item is not in the cart,
/// and transforms into a quantity counter (+/-) when the item is added.
class AddToCartButton extends StatefulWidget {
  /// Current quantity of this product in the cart. 0 = not in cart.
  final int qty;

  /// Whether the product can be added to cart (in stock, has price, etc.).
  final bool canAdd;

  /// Called when the user taps the add-to-cart icon (qty == 0).
  final FutureOr<void> Function()? onAdd;

  /// Called when the user taps the `+` button (qty > 0).
  final VoidCallback? onIncrement;

  /// Called when the user taps the `-` button (qty > 0).
  final VoidCallback? onDecrement;

  /// Size of the circle button when in "add" mode.
  final double size;

  /// Icon size inside the circle.
  final double iconSize;

  /// Optional custom background color for the legacy add/counter surfaces.
  final Color? backgroundColor;

  /// Optional custom foreground/icon color.
  final Color? foregroundColor;

  /// Optional custom border color.
  final Color? borderColor;

  /// Optional custom border radius.
  final BorderRadius? borderRadius;

  final AddToCartCounterMode counterMode;
  final Color? idleBackgroundColor;
  final Color? activeBackgroundColor;

  const AddToCartButton({
    super.key,
    required this.qty,
    this.canAdd = true,
    this.onAdd,
    this.onIncrement,
    this.onDecrement,
    this.size = LexiTouchTargets.min,
    this.iconSize = 20,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderRadius,
    this.counterMode = AddToCartCounterMode.replaceButton,
    this.idleBackgroundColor,
    this.activeBackgroundColor,
    this.requiresOptionSelection = false,
  });

  final bool requiresOptionSelection;

  @override
  State<AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<AddToCartButton>
    with SingleTickerProviderStateMixin {
  bool _busy = false;

  Future<void> _handleAdd() async {
    if (widget.qty > 0 &&
        widget.counterMode == AddToCartCounterMode.externalFullWidth) {
      return;
    }
    if (widget.onAdd == null || _busy) return;
    _busy = true;
    HapticFeedback.mediumImpact();
    try {
      await widget.onAdd!.call();
    } finally {
      _busy = false;
    }
  }

  void _handleIncrement() {
    HapticFeedback.lightImpact();
    widget.onIncrement?.call();
  }

  void _handleDecrement() {
    HapticFeedback.lightImpact();
    widget.onDecrement?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.requiresOptionSelection) {
      return _buildOptionsButton();
    }

    if (widget.counterMode == AddToCartCounterMode.externalFullWidth) {
      return _buildExternalCartButton(isActive: widget.qty > 0);
    }

    if (widget.qty <= 0) {
      return _buildAddButton();
    }
    return _buildCounter();
  }

  Widget _buildOptionsButton() {
    final r = widget.borderRadius ?? BorderRadius.circular(widget.size / 2);
    final isCircular = r == BorderRadius.circular(widget.size / 2);

    return Tooltip(
      message: context.l10n.addToCartSelectOptions,
      child: Material(
        color: Colors.transparent,
        shape: isCircular
            ? const CircleBorder()
            : RoundedRectangleBorder(borderRadius: r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: isCircular
              ? const CircleBorder()
              : RoundedRectangleBorder(borderRadius: r),
          onTap: _handleAdd,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: isCircular ? null : r,
              shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
              color: LexiColors.neutral200,
              border: Border.all(color: LexiColors.neutral300),
              boxShadow: LexiShadows.sm,
            ),
            width: widget.size,
            height: widget.size,
            child: Center(
              child: Icon(
                Icons.tune_rounded,
                size: widget.iconSize,
                color: LexiColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExternalCartButton({required bool isActive}) {
    final isEnabled = widget.canAdd && widget.onAdd != null;
    final background = !isEnabled
        ? LexiColors.neutral200
        : isActive
        ? (widget.activeBackgroundColor ?? LexiColors.neutral200)
        : (widget.idleBackgroundColor ?? LexiColors.brandPrimary);
    final border = isActive
        ? LexiColors.neutral300
        : (widget.borderColor ?? background);
    final radius = widget.borderRadius ?? BorderRadius.circular(14);

    return Tooltip(
      message: isActive ? context.l10n.addToCartInCart : context.l10n.addToCart,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: radius,
          onTap: isEnabled && !isActive ? _handleAdd : null,
          child: Ink(
            width: double.infinity,
            height: widget.size,
            decoration: BoxDecoration(
              color: background,
              borderRadius: radius,
              border: Border.all(color: border),
            ),
            child: Center(
              child: Icon(
                Icons.add_shopping_cart_rounded,
                size: widget.iconSize,
                color: widget.foregroundColor ?? LexiColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    final isEnabled = widget.canAdd && widget.onAdd != null;
    final bg =
        widget.backgroundColor ??
        (isEnabled ? LexiColors.primaryYellow : LexiColors.gray300);
    final fg =
        widget.foregroundColor ??
        (isEnabled ? LexiColors.darkBlack : LexiColors.gray500);
    final border = widget.borderColor ?? bg;
    final r = widget.borderRadius ?? BorderRadius.circular(widget.size / 2);
    final isCircular = r == BorderRadius.circular(widget.size / 2);

    return Tooltip(
      message: context.l10n.addToCart,
      child: Material(
        color: Colors.transparent,
        shape: isCircular
            ? const CircleBorder()
            : RoundedRectangleBorder(borderRadius: r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: isCircular
              ? const CircleBorder()
              : RoundedRectangleBorder(borderRadius: r),
          onTap: isEnabled ? _handleAdd : null,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: isCircular ? null : r,
              shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
              color: bg,
              border: Border.all(color: border),
              boxShadow: LexiShadows.cta,
            ),
            width: widget.size,
            height: widget.size,
            child: Center(
              child: Icon(
                Icons.shopping_cart,
                size: widget.iconSize,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCounter() {
    final counterHeight = widget.size;
    final btnSize = counterHeight <= 40 ? 28.0 : counterHeight;
    final qtyMinWidth = counterHeight <= 40 ? 20.0 : 24.0;
    final bg = widget.backgroundColor ?? LexiColors.primaryYellow;
    final fg = widget.foregroundColor ?? LexiColors.darkBlack;
    final r = widget.borderRadius ?? BorderRadius.circular(counterHeight / 2);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 140),
      switchInCurve: LexiMotion.standardCurve,
      child: Container(
        key: const ValueKey('cart_counter'),
        height: counterHeight,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: r,
          boxShadow: LexiShadows.cta,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: btnSize,
              height: counterHeight,
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _handleDecrement,
                  child: Center(
                    child: Icon(
                      widget.qty == 1 ? Icons.delete_outline : Icons.remove,
                      size: 12,
                      color: widget.qty == 1 ? LexiColors.discountRed : fg,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              constraints: BoxConstraints(minWidth: qtyMinWidth),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 110),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Text(
                  '${widget.qty}',
                  key: ValueKey<int>(widget.qty),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: fg,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: btnSize,
              height: counterHeight,
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _handleIncrement,
                  child: Center(child: Icon(Icons.add, size: 12, color: fg)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
