/// ShamCash payment gateway configuration.
///
/// These values are fetched from the WordPress backend via the Lexi API
/// settings endpoint. Runtime payment must not fall back to demo merchant data.
library;

import '../../l10n/l10n_global.dart';

class ShamCashConfig {
  static String get displayNameArabic => appL10n.shamCash;

  /// Merchant display name shown on payment screen.
  static String get accountName => appL10n.shamStoreName;

  /// Static QR code value for ShamCash payment scanning.
  static const String qrValue = '';

  /// Barcode value for ShamCash payment scanning.
  static const String barcodeValue = '';

  static String get notesHint => appL10n.typeTheOrderNumberHere;
}
