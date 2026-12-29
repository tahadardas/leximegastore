import 'package:flutter/widgets.dart';

import 'app_localizations.dart';
import 'l10n_global.dart';

extension L10nX on BuildContext {
  /// Falls back to the app-wide selected language when the widget tree has no
  /// localization delegates (for example in isolated widget tests).
  AppLocalizations get l10n => AppLocalizations.of(this) ?? appL10n;
}
