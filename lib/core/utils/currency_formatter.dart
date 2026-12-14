import '../../l10n/l10n_global.dart';
import 'package:intl/intl.dart';

/// Unified money formatting for Lexi app prices.
abstract class CurrencyFormatter {
  static String get sypSymbol => appL10n.currencySymbol;

  static final Map<int, NumberFormat> _formatCache = {};

  static String formatAmount(
    num? value, {
    int decimalDigits = 0,
    bool withSymbol = true,
    String? symbol,
  }) {
    final amount = value ?? 0;
    final formatter = _formatCache.putIfAbsent(
      decimalDigits,
      () => NumberFormat.currency(
        locale: 'en_US',
        symbol: '',
        decimalDigits: decimalDigits,
      ),
    );

    final number = formatter.format(amount).trim();
    if (!withSymbol) {
      return number;
    }
    return '$number ${symbol ?? sypSymbol}';
  }

  static String formatAmountOrUnavailable(
    num? value, {
    int decimalDigits = 0,
    bool withSymbol = true,
    String? symbol,
    String? unavailableText,
  }) {
    if (value == null || value <= 0) {
      return unavailableText ?? appL10n.notAvailable;
    }
    return formatAmount(
      value,
      decimalDigits: decimalDigits,
      withSymbol: withSymbol,
      symbol: symbol,
    );
  }
}
