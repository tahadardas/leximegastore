import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../l10n/l10n.dart';
import '../../data/electronic_payment.dart';

/// Follows one electronic payment. Only the server decides whether it was
/// paid: coming back from the payment page proves nothing.
class ShamCashElectronicPaymentPage extends ConsumerStatefulWidget {
  const ShamCashElectronicPaymentPage({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<ShamCashElectronicPaymentPage> createState() =>
      _ShamCashElectronicPaymentPageState();
}

class _ShamCashElectronicPaymentPageState
    extends ConsumerState<ShamCashElectronicPaymentPage>
    with WidgetsBindingObserver {
  PendingElectronicPayment? _pending;
  ElectronicPayment? _payment;
  bool _busy = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The customer returns from the browser.
    if (state == AppLifecycleState.resumed && !_busy) {
      _load();
    }
  }

  /// Reads the status, or opens a bill when there is none yet or on retry.
  Future<void> _load({bool start = false}) async {
    setState(() {
      _busy = true;
      _error = false;
    });
    try {
      final store = ref.read(pendingElectronicPaymentStoreProvider);
      final repository = ref.read(electronicPaymentRepositoryProvider);
      var pending = _pending ?? await store.find(widget.orderId);
      if (pending == null) {
        // Already finished, or this device did not create the order.
        if (mounted) setState(() => _busy = false);
        return;
      }

      final payment = start || pending.paymentId <= 0
          ? await repository.start(pending)
          : await repository.status(pending);
      if (payment.paymentId != pending.paymentId) {
        pending = pending.copyWith(paymentId: payment.paymentId);
        await store.save(pending);
      }
      // Once money has been received there is nothing left to recover here,
      // whether or not part of it was returned afterwards.
      if (payment.hasBeenReceived) {
        await store.remove(widget.orderId);
      }
      if (!mounted) return;
      setState(() {
        _pending = pending;
        _payment = payment;
        _busy = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = true;
        });
      }
    }
  }

  Future<void> _openPaymentPage(String url) async {
    final uri = Uri.tryParse(url);
    var opened = false;
    if (uri != null && uri.scheme == 'https') {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.electronicCannotOpen)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final payment = _payment;
    final (icon, color, title) = switch (payment) {
      null => (Icons.info_outline, Colors.grey, l10n.electronicNoDetails),
      _ when payment.isRefundPending => (
        Icons.sync,
        Colors.orange,
        l10n.electronicRefundPending,
      ),
      _ when payment.isFullyRefunded => (
        Icons.undo,
        Colors.blueGrey,
        l10n.electronicRefunded,
      ),
      _ when payment.isPaid => (
        Icons.check_circle,
        Colors.green,
        l10n.electronicPaid,
      ),
      _ when payment.state == 'expired' => (
        Icons.timer_off,
        Colors.orange,
        l10n.electronicExpired,
      ),
      _ when payment.hasFailed => (
        Icons.cancel,
        Colors.red,
        l10n.electronicFailed,
      ),
      _ => (Icons.hourglass_top, Colors.blueGrey, l10n.electronicPending),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.electronicTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else ...[
            Icon(icon, size: 72, color: color),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
          const SizedBox(height: 16),
          Text(
            l10n.electronicOrder(widget.orderId),
            textAlign: TextAlign.center,
          ),
          if (payment != null) ...[
            Text(l10n.electronicBillInfo, textAlign: TextAlign.center),
            Text(
              '${CurrencyFormatter.formatAmount(payment.amount)} (${payment.currency})',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (payment.isPaid)
              Text(
                l10n.electronicReference(payment.paymentId),
                textAlign: TextAlign.center,
              ),
          ],
          if (_error) ...[
            const SizedBox(height: 16),
            Text(l10n.electronicStatusError, textAlign: TextAlign.center),
          ],
          const SizedBox(height: 24),
          if (!_busy && payment != null && payment.paymentUrl.isNotEmpty)
            FilledButton(
              onPressed: () => _openPaymentPage(payment.paymentUrl),
              child: Text(l10n.electronicOpenPage),
            ),
          if (!_busy && payment != null && payment.canRetry)
            FilledButton(
              onPressed: () => _load(start: true),
              child: Text(l10n.electronicRetry),
            ),
          if (!_busy &&
              (_error || (payment != null && !payment.hasBeenReceived)))
            TextButton(onPressed: _load, child: Text(l10n.electronicCheck)),
        ],
      ),
    );
  }
}
