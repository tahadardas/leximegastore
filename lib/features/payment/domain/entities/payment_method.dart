import '../../../../l10n/l10n_global.dart';

enum PaymentMethod { cod, shamCash, shamCashElectronic }

extension PaymentMethodX on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cod:
        return appL10n.checkoutCod;
      case PaymentMethod.shamCash:
        return appL10n.shamCash;
      case PaymentMethod.shamCashElectronic:
        return appL10n.electronicMethod;
    }
  }
}
