import 'package:flutter/widgets.dart';

import '../../../../l10n/l10n.dart';

/// Normalizes a raw order status slug coming from the API.
String normalizeOrderStatus(String raw) {
  var value = raw.trim().toLowerCase().replaceAll('_', '-');
  if (value.startsWith('wc-')) {
    value = value.substring(3);
  }
  // Legacy truncated custom status (post_status column limit).
  if (value == 'pending-verificat') {
    return 'pending-verification';
  }
  return value;
}

/// Customer-facing label for every status the store API can send.
String orderStatusLabel(BuildContext context, String rawStatus) {
  final l10n = context.l10n;
  switch (normalizeOrderStatus(rawStatus)) {
    case 'pending-verification':
    case 'on-hold':
      return l10n.orderStatusAwaitingPayment;
    case 'pending':
      return l10n.orderStatusPending;
    case 'processing':
      return l10n.orderStatusProcessing;
    case 'shipped':
      return l10n.orderStatusShipped;
    case 'out-for-delivery':
      return l10n.orderStatusOutForDelivery;
    case 'delivered':
      return l10n.orderStatusDelivered;
    case 'delivered-unpaid':
      return l10n.orderStatusDeliveredUnpaid;
    case 'completed':
      return l10n.orderStatusCompleted;
    case 'cancelled':
      return l10n.orderStatusCancelled;
    case 'failed':
      return l10n.orderStatusFailed;
    case 'refunded':
      return l10n.orderStatusRefunded;
    default:
      return rawStatus;
  }
}

/// Statuses in which the customer may confirm or refuse receipt. Mirrors the
/// server rule so the buttons are never offered for an order that is still
/// with the store.
bool canCustomerDecideReceipt(String rawStatus) {
  switch (normalizeOrderStatus(rawStatus)) {
    case 'out-for-delivery':
    case 'delivered-unpaid':
      return true;
    default:
      return false;
  }
}
