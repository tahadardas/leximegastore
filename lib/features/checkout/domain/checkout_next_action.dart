/// Actions the server may ask for after an order is created.
///
/// Anything outside this list is a protocol error: a missing or unknown
/// financial action must never be treated as a completed cash order.
enum CheckoutActionType {
  done('done'),
  uploadProof('upload_proof'),
  openPaymentUrl('open_payment_url'),
  paymentPending('payment_pending');

  const CheckoutActionType(this.wireName);

  final String wireName;

  static CheckoutActionType? parse(Object? raw) {
    final value = raw?.toString().trim().toLowerCase();
    for (final type in values) {
      if (type.wireName == value) {
        return type;
      }
    }
    return null;
  }

  /// The order needs no further online step before it counts as placed.
  bool get completesPurchase => this == done || this == uploadProof;
}
