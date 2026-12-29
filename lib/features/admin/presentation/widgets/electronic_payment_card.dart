import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/constants/endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/safe_parsers.dart';
import '../../../../l10n/l10n.dart';

final adminElectronicPaymentsProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, int>((ref, orderId) async {
      final response = await ref
          .read(dioClientProvider)
          .get(Endpoints.adminShamCashElectronicHistory(orderId));
      final payments = extractMap(response.data)['payments'];
      return [
        if (payments is List)
          for (final item in payments) extractMap(item),
      ];
    });

/// Electronic payments of one order, kept apart from the manual receipt
/// review. Hidden for orders that have none.
class ElectronicPaymentCard extends ConsumerWidget {
  const ElectronicPaymentCard({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments =
        ref.watch(adminElectronicPaymentsProvider(orderId)).valueOrNull ??
        const <Map<String, dynamic>>[];
    if (payments.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.electronicTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final payment in payments) ...[
              const Divider(),
              SelectableText('${payment['merchant_bill_number']}'),
              Text(l10n.electronicAdminState('${payment['state']}')),
              Text(
                l10n.electronicAdminAmounts(
                  CurrencyFormatter.formatAmount(
                    parseDouble(payment['amount']),
                  ),
                  CurrencyFormatter.formatAmount(
                    parseDouble(payment['refunded_amount']),
                  ),
                ),
              ),
              if (const {
                'paid',
                'partially_refunded',
              }.contains(payment['state']))
                TextButton.icon(
                  icon: const Icon(Icons.undo),
                  label: Text(l10n.electronicRefund),
                  onPressed: () async {
                    await showDialog<void>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) =>
                          _RefundDialog(paymentId: parseInt(payment['id'])),
                    );
                    ref.invalidate(adminElectronicPaymentsProvider(orderId));
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RefundDialog extends ConsumerStatefulWidget {
  const _RefundDialog({required this.paymentId});

  final int paymentId;

  @override
  ConsumerState<_RefundDialog> createState() => _RefundDialogState();
}

class _RefundDialogState extends ConsumerState<_RefundDialog> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();

  /// One key per dialog: pressing again after a lost reply refunds once.
  final String _key = List.generate(
    16,
    (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();

  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final amount = double.tryParse(_amount.text.trim()) ?? 0;
    if (amount <= 0 || _reason.text.trim().isEmpty) {
      setState(() => _message = l10n.electronicRefundMissing);
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final response = await ref
          .read(dioClientProvider)
          .post(
            Endpoints.adminShamCashElectronicRefund(),
            data: <String, dynamic>{
              'payment_id': widget.paymentId,
              'amount': _amount.text.trim(),
              'reason': _reason.text.trim(),
              'idempotency_key': _key,
            },
          );
      final state = extractMap(response.data)['state'];
      if (!mounted) return;
      if (state == 'succeeded') {
        Navigator.of(context).pop();
        return;
      }
      setState(() {
        _busy = false;
        _message = l10n.electronicRefundUnknown;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _message = l10n.electronicRefundUnknown;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.electronicRefund),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.electronicRefundAmount),
          ),
          TextField(
            controller: _reason,
            decoration: InputDecoration(labelText: l10n.electronicRefundReason),
          ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_message!),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.electronicClose),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(l10n.electronicRefundConfirm),
        ),
      ],
    );
  }
}
