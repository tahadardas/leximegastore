import '../core/localization/app_locale_controller.dart';
import 'app_localizations.dart';

/// Localizations for code that has no BuildContext (services, error mappers).
/// Follows the language currently selected in the app.
AppLocalizations get appL10n =>
    lookupAppLocalizations(AppLocaleController.current);
