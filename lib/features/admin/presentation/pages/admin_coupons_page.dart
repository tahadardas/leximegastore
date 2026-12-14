import '../../../../l10n/l10n_global.dart';
import '../../../../l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../app/theme/lexi_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/ui/lexi_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/entities/admin_coupon.dart';
import '../controllers/admin_coupons_controller.dart';

class AdminCouponsPage extends ConsumerWidget {
  const AdminCouponsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final couponsAsync = ref.watch(adminCouponsControllerProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCouponDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: couponsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('\u062e\u0637\u0623: $e')),
        data: (coupons) {
          if (coupons.isEmpty) {
            return Center(child: Text(context.l10n.noCouponsAdded));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(LexiSpacing.md),
            itemCount: coupons.length,
            itemBuilder: (context, index) {
              final coupon = coupons[index];
              final isExpired =
                  coupon.dateExpires != null &&
                  coupon.dateExpires!.isBefore(DateTime.now());

              return Card(
                margin: const EdgeInsets.only(bottom: LexiSpacing.md),
                child: ListTile(
                  title: Row(
                    children: [
                      Text(
                        coupon.code.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Courier',
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: LexiSpacing.sm),
                      if (isExpired)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            context.l10n.ended,
                            style: TextStyle(color: Colors.red, fontSize: 10),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_describeDiscount(coupon)),
                      if (coupon.usageLimit != null)
                        Text(
                          context.l10n.used(
                            coupon.usageCount,
                            coupon.usageLimit ?? '—',
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                      if (coupon.dateExpires != null)
                        Text(
                          context.l10n.expires(
                            DateFormat(
                              'yyyy-MM-dd',
                            ).format(coupon.dateExpires!),
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: LexiColors.primary),
                        onPressed: () =>
                            _showCouponDialog(context, ref, coupon: coupon),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _confirmDelete(context, ref, coupon),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _describeDiscount(AdminCoupon coupon) {
    if (coupon.discountType == 'percent') {
      return appL10n.off(coupon.amount);
    } else if (coupon.discountType == 'fixed_cart') {
      return appL10n.fixedDiscount(
        CurrencyFormatter.formatAmount(coupon.amount),
      );
    } else {
      return appL10n.productDiscount(
        CurrencyFormatter.formatAmount(coupon.amount),
      );
    }
  }

  void _showCouponDialog(
    BuildContext context,
    WidgetRef ref, {
    AdminCoupon? coupon,
  }) {
    showDialog(
      context: context,
      builder: (context) => _AdminCouponDialog(coupon: coupon),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, AdminCoupon coupon) {
    LexiAlert.confirm(
      context,
      title: context.l10n.deleteCoupon,
      text: context.l10n.deleteTheCoupon(coupon.code),
      confirmText: context.l10n.commonDeleteWord,
      cancelText: context.l10n.commonCancel,
      onConfirm: () {
        ref
            .read(adminCouponsControllerProvider.notifier)
            .deleteCoupon(coupon.id);
      },
    );
  }
}

class _AdminCouponDialog extends ConsumerStatefulWidget {
  final AdminCoupon? coupon;
  const _AdminCouponDialog({this.coupon});

  @override
  ConsumerState<_AdminCouponDialog> createState() => _AdminCouponDialogState();
}

class _AdminCouponDialogState extends ConsumerState<_AdminCouponDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeController;
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late TextEditingController _usageLimitController;
  late TextEditingController _minAmountController;

  String _discountType = 'fixed_cart';
  DateTime? _dateExpires;
  bool _individualUse = false;
  bool _excludeSaleItems = false;

  @override
  void initState() {
    super.initState();
    final c = widget.coupon;
    _codeController = TextEditingController(text: c?.code ?? '');
    _amountController = TextEditingController(text: c?.amount.toString() ?? '');
    _descriptionController = TextEditingController(text: c?.description ?? '');
    _usageLimitController = TextEditingController(
      text: c?.usageLimit?.toString() ?? '',
    );
    _minAmountController = TextEditingController(
      text: c?.minimumAmount.toString() ?? '',
    );

    if (c != null) {
      _discountType = c.discountType;
      _dateExpires = c.dateExpires;
      _individualUse = c.individualUse;
      _excludeSaleItems = c.excludeSaleItems;
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _usageLimitController.dispose();
    _minAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.coupon != null;
    return AlertDialog(
      title: Text(isEditing ? context.l10n.editCoupon : context.l10n.addCoupon),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _codeController,
                decoration: InputDecoration(labelText: context.l10n.couponCode),
                validator: (v) => v!.isEmpty ? context.l10n.msgRequired : null,
              ),
              const SizedBox(height: LexiSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: _discountType,
                decoration: InputDecoration(
                  labelText: context.l10n.discountType,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'percent',
                    child: Text(context.l10n.percentage),
                  ),
                  DropdownMenuItem(
                    value: 'fixed_cart',
                    child: Text(context.l10n.fixedCartDiscount),
                  ),
                  DropdownMenuItem(
                    value: 'fixed_product',
                    child: Text(context.l10n.fixedProductDiscount),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) _discountType = val;
                },
              ),
              const SizedBox(height: LexiSpacing.sm),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: context.l10n.discountValue,
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (v) => v!.isEmpty ? context.l10n.msgRequired : null,
              ),
              const SizedBox(height: LexiSpacing.sm),
              TextFormField(
                controller: _minAmountController,
                decoration: InputDecoration(
                  labelText: context.l10n.minimumOrderAmount,
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: LexiSpacing.sm),
              TextFormField(
                controller: _usageLimitController,
                decoration: InputDecoration(
                  labelText: context.l10n.usageLimit,
                  helperText: context.l10n.leaveEmptyForUnlimited,
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: LexiSpacing.sm),
              ListTile(
                title: Text(context.l10n.expiryDate),
                subtitle: Text(
                  _dateExpires == null
                      ? context.l10n.none
                      : DateFormat('yyyy-MM-dd').format(_dateExpires!),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_dateExpires != null)
                      IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () => setState(() => _dateExpires = null),
                      ),
                    IconButton(
                      icon: const Icon(Icons.calendar_today, size: 20),
                      onPressed: _pickDate,
                    ),
                  ],
                ),
              ),
              CheckboxListTile(
                title: Text(context.l10n.individualUseOnly),
                value: _individualUse,
                onChanged: (val) =>
                    setState(() => _individualUse = val == true),
              ),
              CheckboxListTile(
                title: Text(context.l10n.excludeDiscountedProducts),
                value: _excludeSaleItems,
                onChanged: (val) =>
                    setState(() => _excludeSaleItems = val == true),
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: context.l10n.descriptionOptional,
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.commonCancel),
        ),
        AppButton(
          label: isEditing ? context.l10n.save : context.l10n.actionAdd,
          onPressed: _save,
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateExpires ?? now.add(const Duration(days: 7)),
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() => _dateExpires = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final code = _codeController.text.trim();
    final amount = double.tryParse(_amountController.text) ?? 0;
    final minAmount = double.tryParse(_minAmountController.text);
    final usageLimit = int.tryParse(_usageLimitController.text);
    final description = _descriptionController.text.trim();

    if (widget.coupon != null) {
      // Update
      await ref
          .read(adminCouponsControllerProvider.notifier)
          .updateCoupon(
            widget.coupon!.id,
            code: code,
            discountType: _discountType,
            amount: amount,
            minimumAmount: minAmount,
            usageLimit: usageLimit,
            description: description,
            dateExpires: _dateExpires,
            clearDateExpires: _dateExpires == null,
            individualUse: _individualUse,
            excludeSaleItems: _excludeSaleItems,
          );
    } else {
      // Create
      await ref
          .read(adminCouponsControllerProvider.notifier)
          .createCoupon(
            code: code,
            discountType: _discountType,
            amount: amount,
            minimumAmount: minAmount,
            usageLimit: usageLimit,
            description: description,
            dateExpires: _dateExpires,
            individualUse: _individualUse,
            excludeSaleItems: _excludeSaleItems,
          );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }
}
