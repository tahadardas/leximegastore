import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../config/constants/endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/utils/safe_parsers.dart';

/// State of one electronic payment as reported by the store's server.
class ElectronicPayment {
  const ElectronicPayment({
    required this.paymentId,
    required this.state,
    required this.amount,
    required this.currency,
    required this.paymentUrl,
    required this.canRetry,
  });

  factory ElectronicPayment.fromJson(Map<String, dynamic> json) {
    return ElectronicPayment(
      paymentId: parseInt(json['payment_id']),
      state: (json['state'] ?? '').toString(),
      amount: parseDouble(json['amount']),
      currency: (json['currency'] ?? 'SYP').toString(),
      paymentUrl: (json['payment_url'] ?? '').toString(),
      canRetry: json['can_retry'] == true,
    );
  }

  final int paymentId;
  final String state;
  final double amount;
  final String currency;
  final String paymentUrl;
  final bool canRetry;

  /// Money was received at some point, even if part or all of it has been
  /// returned since. This is history, not the current state of the payment.
  bool get hasBeenReceived => const <String>{
    'paid',
    'refund_pending',
    'partially_refunded',
    'refunded',
  }.contains(state);

  /// The customer's payment currently stands: paid in full, or paid with
  /// part of it returned. A refunded or refunding payment is not "paid".
  bool get isPaid =>
      const <String>{'paid', 'partially_refunded'}.contains(state);

  bool get isRefundPending => state == 'refund_pending';
  bool get isPartiallyRefunded => state == 'partially_refunded';
  bool get isFullyRefunded => state == 'refunded';

  bool get hasFailed =>
      const <String>{'failed', 'expired', 'cancelled'}.contains(state);
}

/// What the app needs to come back to a payment after being closed.
class PendingElectronicPayment {
  const PendingElectronicPayment({
    required this.orderId,
    required this.paymentId,
    required this.token,
  });

  final String orderId;
  final int paymentId;

  /// Proves to the server that this device created the order.
  final String token;

  PendingElectronicPayment copyWith({int? paymentId}) {
    return PendingElectronicPayment(
      orderId: orderId,
      paymentId: paymentId ?? this.paymentId,
      token: token,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'order_id': orderId,
    'payment_id': paymentId,
    'token': token,
  };
}

/// Where the pending payments are kept. The default is the platform's
/// encrypted storage; tests pass an in-memory one.
abstract class PendingPaymentVault {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class _SecureVault implements PendingPaymentVault {
  const _SecureVault(this._store);
  final SecureStore _store;

  @override
  Future<String?> read(String key) => _store.readValue(key);

  @override
  Future<void> write(String key, String value) => _store.writeValue(key, value);
}

class PendingElectronicPaymentStore {
  PendingElectronicPaymentStore({PendingPaymentVault? vault})
    : _vault = vault ?? _SecureVault(SecureStore());

  static const _key = 'lexi.payment.electronic.pending';
  final PendingPaymentVault _vault;

  /// Reads the secure copy. If only the old plain SharedPreferences copy
  /// exists, it is moved over: written securely first, read back and
  /// compared, and only then removed. A failure keeps the old copy, so an
  /// open payment can always be recovered.
  Future<String> _raw() async {
    String? secure;
    try {
      secure = await _vault.read(_key);
    } catch (_) {
      secure = null;
    }
    if (secure != null && secure.isNotEmpty) {
      return secure;
    }
    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString(_key);
    if (legacy == null || legacy.isEmpty) {
      return '[]';
    }
    try {
      await _vault.write(_key, legacy);
      if (await _vault.read(_key) == legacy) {
        await prefs.remove(_key);
      }
    } catch (_) {
      // Secure storage unavailable: keep using the old copy for now.
    }
    return legacy;
  }

  Future<List<PendingElectronicPayment>> all() async {
    try {
      final decoded = jsonDecode(await _raw()) as List;
      return [
        for (final item in decoded.cast<Map<String, dynamic>>())
          PendingElectronicPayment(
            orderId: item['order_id'] as String,
            paymentId: parseInt(item['payment_id']),
            token: item['token'] as String,
          ),
      ];
    } catch (_) {
      return const <PendingElectronicPayment>[];
    }
  }

  Future<PendingElectronicPayment?> find(String orderId) async {
    for (final item in await all()) {
      if (item.orderId == orderId) {
        return item;
      }
    }
    return null;
  }

  Future<void> save(PendingElectronicPayment payment) async {
    final others = (await all()).where((e) => e.orderId != payment.orderId);
    await _write([...others, payment]);
  }

  Future<void> remove(String orderId) async {
    await _write((await all()).where((e) => e.orderId != orderId).toList());
  }

  Future<void> _write(List<PendingElectronicPayment> items) async {
    final encoded = jsonEncode([for (final item in items) item.toJson()]);
    try {
      await _vault.write(_key, encoded);
      // The secure copy is now the only one.
      final prefs = await SharedPreferences.getInstance();
      if (await _vault.read(_key) == encoded) {
        await prefs.remove(_key);
      }
    } catch (_) {
      // Never lose an open payment: fall back to the old storage.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, encoded);
    }
  }
}

class ElectronicPaymentRepository {
  const ElectronicPaymentRepository(this._client);

  final DioClient _client;

  Future<bool> isAvailable() async {
    try {
      final response = await _client.get(Endpoints.shamCashConfig());
      final electronic = extractMap(extractMap(response.data)['electronic']);
      return electronic['enabled'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<ElectronicPayment> status(PendingElectronicPayment pending) async {
    final response = await _client.get(
      Endpoints.shamCashElectronicStatus(pending.paymentId),
      queryParameters: <String, dynamic>{'payment_token': pending.token},
    );
    return ElectronicPayment.fromJson(extractMap(response.data));
  }

  /// Opens a bill for the order, or returns the one still in progress.
  Future<ElectronicPayment> start(PendingElectronicPayment pending) async {
    final response = await _client.post(
      Endpoints.shamCashElectronicCreate(),
      data: <String, dynamic>{
        'order_id': pending.orderId,
        'payment_token': pending.token,
      },
    );
    return ElectronicPayment.fromJson(extractMap(response.data));
  }
}

final pendingElectronicPaymentStoreProvider =
    Provider<PendingElectronicPaymentStore>(
      (ref) => PendingElectronicPaymentStore(
        vault: _SecureVault(ref.read(secureStoreProvider)),
      ),
    );

final electronicPaymentRepositoryProvider =
    Provider<ElectronicPaymentRepository>(
      (ref) => ElectronicPaymentRepository(ref.read(dioClientProvider)),
    );

final electronicPaymentAvailableProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.read(electronicPaymentRepositoryProvider).isAvailable(),
);

final pendingElectronicPaymentsProvider =
    FutureProvider.autoDispose<List<PendingElectronicPayment>>(
      (ref) => ref.read(pendingElectronicPaymentStoreProvider).all(),
    );
