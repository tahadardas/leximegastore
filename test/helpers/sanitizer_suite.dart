import 'package:flutter_test/flutter_test.dart';

/// Minimal sanitizer implementation matching app_logger.dart logic.
String maskPhone(String value) {
  final cleaned = value.replaceAll(RegExp(r'\D'), '');
  if (cleaned.length < 8) return value;
  final prefix = cleaned.substring(0, 2);
  final suffix = cleaned.substring(cleaned.length - 2);
  return '$prefix******$suffix';
}

String sanitizeValue(dynamic value, {String? key}) {
  final normalizedKey = (key ?? '').toLowerCase();

  if (value == null) return 'null';

  const sensitive = [
    'password',
    'pass',
    'token',
    'authorization',
    'auth',
    'secret',
    'cookie',
    'set-cookie',
    'bearer',
  ];
  if (sensitive.any((e) => normalizedKey.contains(e))) {
    return '***';
  }

  if (normalizedKey.contains('phone')) return maskPhone(value.toString());

  final text = value.toString();
  var sanitized = text.replaceAllMapped(
    RegExp(r'\b09\d{8}\b'),
    (match) => maskPhone(match.group(0)!),
  );

  if (text.length > 400) {
    sanitized = '${sanitized.substring(0, 400)}...';
  }

  return sanitized;
}

void sanitizerTests() {
  group('Sanitizer', () {
    test('masks password values', () {
      expect(sanitizeValue('secret123', key: 'password'), '***');
    });

    test('masks token values', () {
      expect(sanitizeValue('eyJhbGciOiJIUzI1NiJ9.xxx', key: 'token'), '***');
    });

    test('masks authorization header', () {
      expect(sanitizeValue('Bearer abc123', key: 'Authorization'), '***');
    });

    test('masks phone numbers', () {
      final result = sanitizeValue('0912345678', key: 'phone');
      expect(result, '09******78');
    });

    test('masks phone numbers in text', () {
      final result = sanitizeValue('Call 0912345678 now');
      expect(result, contains('09******78'));
    });

    test('masks cookie values', () {
      expect(sanitizeValue('PHPSESSID=abc123', key: 'Set-Cookie'), '***');
    });

    test('handles null value', () {
      expect(sanitizeValue(null, key: 'any'), 'null');
    });

    test('truncates long values', () {
      final long = 'a' * 500;
      final result = sanitizeValue(long);
      expect(result.length, 403); // 400 + '...'
    });

    test('passes through normal strings', () {
      expect(sanitizeValue('hello world'), 'hello world');
    });

    test('masks bearer token', () {
      expect(sanitizeValue('Bearer some.jwt.token', key: 'bearer'), '***');
    });
  });
}
