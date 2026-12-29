import '../../../../l10n/l10n_global.dart';

class ShippingSettings {
  static const double fallbackFreeShippingThreshold = 2500;

  final bool freeShippingEnabled;
  final double freeShippingThreshold;
  final String freeShippingBasis;
  final String bannerTitleAr;
  final String bannerMissingTemplateAr;
  final String bannerSuccessMessageAr;
  final int updatedAt;

  const ShippingSettings({
    required this.freeShippingEnabled,
    required this.freeShippingThreshold,
    required this.freeShippingBasis,
    required this.bannerTitleAr,
    required this.bannerMissingTemplateAr,
    required this.bannerSuccessMessageAr,
    required this.updatedAt,
  });

  factory ShippingSettings.fallback() {
    return ShippingSettings(
      freeShippingEnabled: true,
      freeShippingThreshold: fallbackFreeShippingThreshold,
      freeShippingBasis: 'subtotal_after_discount',
      bannerTitleAr: appL10n.freeShipping,
      bannerMissingTemplateAr: appL10n.addToGetFreeShipping('{amount}'),
      bannerSuccessMessageAr: appL10n.greatYourOrderNowQualifiesFor,
      updatedAt: 0,
    );
  }

  factory ShippingSettings.fromJson(Map<String, dynamic> json) {
    return ShippingSettings(
      freeShippingEnabled: _parseBool(json['free_shipping_enabled']),
      freeShippingThreshold: _parseDouble(
        json['free_shipping_threshold'],
        fallbackFreeShippingThreshold,
      ),
      freeShippingBasis:
          (json['free_shipping_basis'] ?? 'subtotal_after_discount').toString(),
      bannerTitleAr: (json['banner_title_ar'] ?? appL10n.freeShipping)
          .toString(),
      bannerMissingTemplateAr:
          (json['banner_missing_template_ar'] ??
                  appL10n.addToGetFreeShipping('{amount}'))
              .toString(),
      bannerSuccessMessageAr:
          (json['banner_success_message_ar'] ??
                  appL10n.greatYourOrderNowQualifiesFor)
              .toString(),
      updatedAt: (json['updated_at'] is num)
          ? (json['updated_at'] as num).toInt()
          : int.tryParse('${json['updated_at']}') ?? 0,
    );
  }

  double eligibleSubtotal({
    required double subtotalBeforeDiscount,
    required double subtotalAfterDiscount,
  }) {
    if (freeShippingBasis == 'subtotal_before_discount') {
      return subtotalBeforeDiscount.clamp(0, double.infinity).toDouble();
    }
    return subtotalAfterDiscount.clamp(0, double.infinity).toDouble();
  }

  String missingMessage(double missing, String formattedAmount) {
    return bannerMissingTemplateAr.replaceAll('{amount}', formattedAmount);
  }

  static bool _parseBool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value?.toString().toLowerCase().trim() ?? '';
    return text == 'true' || text == '1' || text == 'yes';
  }

  static double _parseDouble(Object? value, double fallback) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
