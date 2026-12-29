abstract final class LoggingConfig {
  static const String sentryDsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: '',
  );

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'production',
  );

  static const String appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '2.0.1+12',
  );

  static bool get sentryEnabled => sentryDsn.trim().isNotEmpty;
}
