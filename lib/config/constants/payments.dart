/// ShamCash payment gateway configuration.
///
/// These values are fetched from the WordPress backend via the Lexi API
/// settings endpoint. Runtime payment must not fall back to demo merchant data.
class ShamCashConfig {
  static const String displayNameArabic = 'شام كاش';

  /// Merchant display name shown on payment screen.
  static const String accountName = 'متجر ليكسي ميجا';

  /// Static QR code value for ShamCash payment scanning.
  static const String qrValue = '';

  /// Barcode value for ShamCash payment scanning.
  static const String barcodeValue = '';

  static const String notesHint = 'اكتب رقم الطلب هنا...';
}
