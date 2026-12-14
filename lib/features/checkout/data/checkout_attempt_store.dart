import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Identifiers the server uses to recognise a repeated checkout.
class CheckoutAttempt {
  const CheckoutAttempt({
    required this.key,
    required this.session,
    required this.replacesUnresolved,
  });

  final String key;
  final String session;

  /// A previous, different checkout was sent and its outcome never arrived.
  final bool replacesUnresolved;
}

/// Persists the current checkout attempt before the first request, so a retry
/// after a timeout or an app restart reuses the same idempotency key.
class CheckoutAttemptStore {
  CheckoutAttemptStore({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const _sessionKey = 'lexi.checkout.session';
  static const _attemptKey = 'lexi.checkout.attempt';
  static const _proofTokenPrefix = 'lexi.checkout.proof.';

  /// After this an identical cart is a new purchase, not a retry.
  static const attemptLifetime = Duration(hours: 24);

  final DateTime Function() _now;

  /// [payload] must hold only what the customer is buying (no GPS or tokens).
  Future<CheckoutAttempt> begin(Map<String, dynamic> payload) async {
    final prefs = await SharedPreferences.getInstance();
    var session = prefs.getString(_sessionKey);
    if (session == null) {
      session = _randomToken();
      await prefs.setString(_sessionKey, session);
    }

    final fingerprint = await _fingerprint(payload);
    final stored = _read(prefs);
    if (stored != null && stored['fingerprint'] == fingerprint) {
      return CheckoutAttempt(
        key: stored['key'] as String,
        session: session,
        replacesUnresolved: false,
      );
    }

    final attempt = CheckoutAttempt(
      key: _randomToken(),
      session: session,
      replacesUnresolved: stored?['unresolved'] == true,
    );
    // While the old outcome is unknown it is replaced only after the
    // customer has been warned, see [acknowledgeUnresolved].
    if (!attempt.replacesUnresolved) {
      await _write(prefs, attempt.key, fingerprint);
    }
    return attempt;
  }

  /// Call just before the request leaves the device.
  Future<void> markSent() => _setUnresolved(true);

  /// The server answered and created no order.
  Future<void> markRejected() => _setUnresolved(false);

  /// The customer was told about the unknown outcome; let the next press go.
  Future<void> acknowledgeUnresolved() => _setUnresolved(false);

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_attemptKey);
  }

  /// Lets this device upload the payment proof for an order it created.
  Future<void> saveProofToken(String orderId, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_proofTokenPrefix$orderId', token);
  }

  Future<String?> proofToken(String orderId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_proofTokenPrefix$orderId');
  }

  Future<void> _setUnresolved(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = _read(prefs);
    if (stored == null) {
      return;
    }
    stored['unresolved'] = value;
    await prefs.setString(_attemptKey, jsonEncode(stored));
  }

  Map<String, dynamic>? _read(SharedPreferences prefs) {
    final raw = prefs.getString(_attemptKey);
    if (raw == null) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final createdAt = DateTime.parse(decoded['created_at'] as String);
      if (_now().difference(createdAt) > attemptLifetime ||
          decoded['key'] is! String) {
        return null;
      }
      return decoded;
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(SharedPreferences prefs, String key, String fingerprint) {
    return prefs.setString(
      _attemptKey,
      jsonEncode(<String, dynamic>{
        'key': key,
        'fingerprint': fingerprint,
        'created_at': _now().toIso8601String(),
        'unresolved': false,
      }),
    );
  }

  Future<String> _fingerprint(Map<String, dynamic> payload) async {
    final hash = await Sha256().hash(utf8.encode(jsonEncode(payload)));
    return base64Url.encode(hash.bytes);
  }

  String _randomToken() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}

final checkoutAttemptStoreProvider = Provider<CheckoutAttemptStore>(
  (ref) => CheckoutAttemptStore(),
);
