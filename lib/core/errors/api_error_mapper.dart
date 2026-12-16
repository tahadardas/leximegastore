import '../../l10n/l10n_global.dart';
import 'user_friendly_errors.dart';

class ApiErrorMapper {
  static String map(dynamic error) {
    return UserFriendlyErrors.from(
      error is Object ? error : Exception(error.toString()),
      fallback: appL10n.anUnexpectedErrorOccurredPleaseTry,
    );
  }
}
