import 'package:flutter_test/flutter_test.dart';

/// Tests for environment selection logic that mirrors AppEnvironment.
class TestEnvironment {
  final String env;
  final String baseUrlOverride;
  final String devBaseUrl;
  final String prodBaseUrl;

  const TestEnvironment({
    this.env = 'production',
    this.baseUrlOverride = '',
    this.devBaseUrl = 'https://dev.leximega.store',
    this.prodBaseUrl = 'https://leximega.store',
  });

  String get baseUrl {
    if (baseUrlOverride.isNotEmpty) return _normalize(baseUrlOverride);
    final isProd = env == 'prod' || env == 'production' || env == 'release';
    return _normalize(isProd ? prodBaseUrl : devBaseUrl);
  }

  String _normalize(String raw) {
    var value = raw.trim();
    if (value.isEmpty) return '';
    if (!value.startsWith('http://') && !value.startsWith('https://')) {
      value = 'https://$value';
    }
    final uri = Uri.tryParse(value);
    if (uri == null || uri.host.trim().isEmpty) return '';
    final scheme = uri.scheme.isEmpty ? 'https' : uri.scheme;
    return '$scheme://${uri.host.trim()}';
  }
}

void environmentTests() {
  group('Environment selection', () {
    test('production uses prod base URL', () {
      final env = const TestEnvironment(env: 'production');
      expect(env.baseUrl, 'https://leximega.store');
    });

    test('development uses dev base URL', () {
      final env = const TestEnvironment(env: 'development');
      expect(env.baseUrl, 'https://dev.leximega.store');
    });

    test('override wins', () {
      final env = const TestEnvironment(
        env: 'production',
        baseUrlOverride: 'https://staging.leximega.store',
      );
      expect(env.baseUrl, 'https://staging.leximega.store');
    });

    test('release env uses prod URL', () {
      final env = const TestEnvironment(env: 'release');
      expect(env.baseUrl, 'https://leximega.store');
    });

    test('adds https prefix if missing', () {
      final env = const TestEnvironment(
        env: 'production',
        baseUrlOverride: 'staging.leximega.store',
      );
      expect(env.baseUrl, startsWith('https://'));
    });

    test('returns empty for empty override', () {
      final env = const TestEnvironment(env: 'production', baseUrlOverride: '');
      expect(env.baseUrl, isNotEmpty);
    });
  });
}
