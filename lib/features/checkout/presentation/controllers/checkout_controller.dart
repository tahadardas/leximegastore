import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../payment/data/electronic_payment.dart';
import '../../../../config/constants/endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/notifications/device_token_store.dart';
import '../../../../core/ai/ai_tracker.dart';
import '../../../../core/locks/submit_locks.dart';
import '../../../../core/utils/safe_parsers.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../../../features/cart/domain/entities/cart_item.dart';
import '../../../../features/cart/presentation/controllers/cart_controller.dart';
import '../../../../features/orders/data/realtime/orders_realtime_service.dart';
import '../../../../features/payment/domain/entities/payment_method.dart';
import '../../../../l10n/l10n_global.dart';
import '../../data/checkout_attempt_store.dart';
import '../../domain/checkout_next_action.dart';

class CheckoutBillingData {
  final String firstName;
  final String lastName;
  final String phone;
  final String address1;
  final String cityName;
  final String? email;
  final String? note;

  const CheckoutBillingData({
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.address1,
    required this.cityName,
    this.email,
    this.note,
  });
}

class CheckoutDeliveryLocationData {
  final double? lat;
  final double? lng;
  final double? accuracyMeters;
  final String fullAddress;
  final String? city;
  final String? area;
  final String? street;
  final String? building;
  final String? postalCode;
  final String? notes;
  final DateTime? capturedAt;

  const CheckoutDeliveryLocationData({
    required this.fullAddress,
    this.lat,
    this.lng,
    this.accuracyMeters,
    this.city,
    this.area,
    this.street,
    this.building,
    this.postalCode,
    this.notes,
    this.capturedAt,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (accuracyMeters != null) 'accuracy_meters': accuracyMeters,
      'full_address': fullAddress,
      if (_hasText(city)) 'city': city!.trim(),
      if (_hasText(area)) 'area': area!.trim(),
      if (_hasText(street)) 'street': street!.trim(),
      if (_hasText(building)) 'building': building!.trim(),
      if (_hasText(postalCode)) 'postal_code': postalCode!.trim(),
      if (_hasText(notes)) 'notes': notes!.trim(),
      if (capturedAt != null)
        'captured_at': capturedAt!.toUtc().toIso8601String(),
    };
  }

  bool _hasText(String? value) => (value ?? '').trim().isNotEmpty;
}

class CheckoutState {
  final PaymentMethod selectedPaymentMethod;
  final bool isProcessing;
  final String? error;

  /// Cart lines the server refused because the store no longer sells them.
  final List<CartItem> unavailableItems;

  const CheckoutState({
    this.selectedPaymentMethod = PaymentMethod.cod,
    this.isProcessing = false,
    this.error,
    this.unavailableItems = const [],
  });

  CheckoutState copyWith({
    PaymentMethod? selectedPaymentMethod,
    bool? isProcessing,
    String? error,
    List<CartItem>? unavailableItems,
  }) {
    return CheckoutState(
      selectedPaymentMethod:
          selectedPaymentMethod ?? this.selectedPaymentMethod,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error,
      unavailableItems: unavailableItems ?? this.unavailableItems,
    );
  }
}

class CheckoutNotifier extends StateNotifier<CheckoutState> {
  final Ref ref;

  CheckoutNotifier(this.ref) : super(const CheckoutState());

  void setPaymentMethod(PaymentMethod method) {
    state = state.copyWith(selectedPaymentMethod: method);
  }

  Future<void> placeOrder({
    required CheckoutBillingData billing,
    CheckoutDeliveryLocationData? deliveryLocation,
    required int shippingCityId,
    required void Function(String orderId) onCodSuccess,
    required void Function(String orderId) onElectronicPayment,
    required void Function({
      required String orderId,
      required double total,
      required String currency,
      required String phone,
      required String? accountName,
      required String? qrValue,
      required String? barcodeValue,
      required String? instructionsAr,
      required String? uploadEndpoint,
    })
    onShamCash,
  }) async {
    await ref.read(submitLocksProvider).runCheckoutSubmit<void>(() async {
      state = state.copyWith(
        isProcessing: true,
        error: null,
        unavailableItems: const [],
      );
      final attempts = ref.read(checkoutAttemptStoreProvider);

      try {
        final cart = ref.read(cartControllerProvider).valueOrNull;
        if (cart == null || cart.items.isEmpty) {
          throw FormatException(appL10n.yourCartIsEmpty);
        }

        final client = ref.read(dioClientProvider);
        final paymentMethod = switch (state.selectedPaymentMethod) {
          PaymentMethod.cod => 'cod',
          PaymentMethod.shamCash => 'sham_cash',
          PaymentMethod.shamCashElectronic => 'sham_cash_electronic',
        };
        final electronic =
            state.selectedPaymentMethod == PaymentMethod.shamCashElectronic;
        final deviceToken = await ref.read(deviceTokenStoreProvider).getToken();
        final customerName = '${billing.firstName} ${billing.lastName}'.trim();
        final fallbackDelivery = CheckoutDeliveryLocationData(
          fullAddress: billing.address1.trim(),
          city: billing.cityName.trim(),
          street: billing.address1.trim(),
          notes: billing.note?.trim(),
        );
        final payloadDeliveryLocation = deliveryLocation ?? fallbackDelivery;

        // What is being bought: identifies a retry of this same checkout.
        final identity = <String, dynamic>{
          'customer': {
            'name': customerName,
            'phone': billing.phone.trim(),
            'email': billing.email?.trim() ?? '',
          },
          'address': {
            'city_id': shippingCityId,
            'street': billing.address1.trim(),
            'notes': billing.note?.trim() ?? '',
          },
          'items': cart.items
              .map(
                (e) => {
                  'product_id': e.productId,
                  'variation_id': e.variationId ?? 0,
                  'qty': e.qty,
                },
              )
              .toList(),
          'payment_method': paymentMethod,
          if (cart.appliedCoupon != null) 'coupon': cart.appliedCoupon!.code,
        };

        final attempt = await attempts.begin(identity);
        if (attempt.replacesUnresolved) {
          await attempts.acknowledgeUnresolved();
          throw FormatException(appL10n.checkoutPreviousUnresolved);
        }

        final payload = <String, dynamic>{
          ...identity,
          'delivery_location': payloadDeliveryLocation.toJson(),
          if (deviceToken != null && deviceToken.isNotEmpty)
            'device_token': deviceToken,
          'idempotency_key': attempt.key,
          if (electronic) 'client_capabilities': ['open_payment_url'],
          'checkout_session': attempt.session,
        };

        if (kDebugMode) {
          debugPrint('[Checkout] create-order request prepared');
        }

        await attempts.markSent();
        final response = await client.post(
          Endpoints.checkoutCreateOrder(),
          data: payload,
          // Allow AuthInterceptor to attach token if user is logged in
        );

        final data = extractMap(response.data);
        final nextAction = extractMap(data['next_action']);

        final orderId = (data['order_id'] ?? '').toString().trim();
        final total = parseDouble(data['total']);
        final currency = (data['currency'] ?? 'SYP').toString();
        if (orderId.isEmpty) {
          throw FormatException(appL10n.theOrderWasNotCreated);
        }

        final action = CheckoutActionType.parse(nextAction['type']);
        final paymentToken = nextAction['payment_token']?.toString() ?? '';
        final awaitsPayment =
            electronic &&
            paymentToken.isNotEmpty &&
            (action == CheckoutActionType.openPaymentUrl ||
                action == CheckoutActionType.paymentPending);
        if (action == null || (!action.completesPurchase && !awaitsPayment)) {
          // Keep the cart and the attempt: pressing again returns this same
          // order instead of creating another one.
          throw FormatException(appL10n.checkoutUnknownAction(orderId));
        }

        // Saved first: the app must be able to return to this payment even if
        // it is closed while the customer is paying.
        if (awaitsPayment) {
          await ref
              .read(pendingElectronicPaymentStoreProvider)
              .save(
                PendingElectronicPayment(
                  orderId: orderId,
                  paymentId: parseInt(nextAction['payment_id']),
                  token: paymentToken,
                ),
              );
        }

        // The order already exists on the server at this point. Nothing below
        // may surface an error, otherwise the customer retries and creates a
        // duplicate order.
        try {
          final proofToken = nextAction['proof_token']?.toString() ?? '';
          if (proofToken.isNotEmpty) {
            await attempts.saveProofToken(orderId, proofToken);
          }
          await attempts.clear();
        } catch (_) {}
        try {
          ref
              .read(aiTrackerProvider)
              .purchase(int.tryParse(orderId) ?? 0, total: total);
        } catch (_) {}

        try {
          await ref.read(cartControllerProvider.notifier).clearCart();
        } catch (_) {}
        try {
          await ref.read(ordersRealtimeServiceProvider).notifyOrderMutation();
        } catch (_) {}

        state = state.copyWith(isProcessing: false, error: null);

        if (awaitsPayment) {
          onElectronicPayment(orderId);
          return;
        }

        if (action == CheckoutActionType.done) {
          onCodSuccess(orderId);
          return;
        }

        onShamCash(
          orderId: orderId,
          total: total,
          currency: currency,
          phone: billing.phone.trim(),
          accountName: nextAction['account_name']?.toString(),
          qrValue: nextAction['qr_value']?.toString(),
          barcodeValue: nextAction['barcode_value']?.toString(),
          instructionsAr: nextAction['instructions_ar']?.toString(),
          uploadEndpoint:
              nextAction['upload_url']?.toString() ??
              nextAction['upload_endpoint']?.toString(),
        );
      } on DioException catch (e) {
        await _recordFailure(attempts, e);
        final unavailable = _unavailableCartItems(e);
        state = state.copyWith(
          isProcessing: false,
          // These have their own notice, with a button to remove each one.
          error: unavailable.isEmpty ? _friendlyDioError(e) : null,
          unavailableItems: unavailable,
        );
      } on FormatException catch (e) {
        state = state.copyWith(isProcessing: false, error: e.message);
      } catch (_) {
        state = state.copyWith(
          isProcessing: false,
          error: appL10n.couldNotCompleteTheOrderPlease,
        );
      }
    });
  }

  Future<void> _recordFailure(
    CheckoutAttemptStore attempts,
    DioException e,
  ) async {
    final status = e.response?.statusCode;
    // No reply or a server crash: the order may exist, keep it unresolved.
    if (status == null || status >= 500) {
      return;
    }

    final payload = extractMap(e.response?.data);
    final code = (extractMap(payload['error'])['code'] ?? payload['code'])
        ?.toString();
    if (code == 'idempotency_conflict') {
      await attempts.clear();
    } else if (code != 'checkout_in_progress') {
      await attempts.markRejected();
    }
  }

  /// Asks the store about every cart line, so the customer learns about a
  /// removed product before filling anything in. A line that cannot be checked
  /// (offline, server error) keeps what was known about it: the server checks
  /// again when the order is placed.
  Future<List<CartItem>> checkAvailability() async {
    final cart = await ref.read(cartControllerProvider.future);
    final client = ref.read(dioClientProvider);
    final known = {for (final item in state.unavailableItems) item.cartKey};

    // Null means "could not tell". An empty set of variations means the
    // product itself is gone.
    final answers = <int, ({bool sold, Set<int> variations})?>{};
    await Future.wait([
      for (final id in {for (final item in cart.items) item.productId})
        () async {
          answers[id] = await _askStore(client, id);
        }(),
    ]);

    final refused = [
      for (final item in cart.items)
        if (switch (answers[item.productId]) {
          null => known.contains(item.cartKey),
          final answer =>
            !answer.sold ||
                (item.variationId != null &&
                    item.variationId! > 0 &&
                    !answer.variations.contains(item.variationId)),
        })
          item,
    ];
    if (mounted) {
      state = state.copyWith(error: state.error, unavailableItems: refused);
    }
    return refused;
  }

  Future<({bool sold, Set<int> variations})?> _askStore(
    DioClient client,
    int productId,
  ) async {
    try {
      final response = await client.get(
        Endpoints.productById('$productId'),
        options: Options(extra: const {'requiresAuth': false}),
      );
      final data = extractMap(response.data);
      final variations = data['variations'];
      if (variations is! List) return null;
      return (
        sold: true,
        variations: {for (final v in variations) parseInt(extractMap(v)['id'])},
      );
    } on DioException catch (e) {
      final error = extractMap(extractMap(e.response?.data)['error']);
      // Only the store saying so counts: a bare 404 can be a routing fault.
      return error['code'] == 'product_not_found'
          ? (sold: false, variations: <int>{})
          : null;
    } catch (_) {
      return null;
    }
  }

  List<CartItem> _unavailableCartItems(DioException e) {
    final error = extractMap(extractMap(e.response?.data)['error']);
    final refused = extractMap(error['details'])['unavailable_items'];
    if (refused is! List) {
      return const [];
    }
    final keys = {
      for (final line in refused.map(extractMap))
        (parseInt(line['product_id']), parseInt(line['variation_id'])),
    };
    final items = ref.read(cartControllerProvider).valueOrNull?.items;
    return [
      for (final item in items ?? const <CartItem>[])
        if (keys.contains((item.productId, item.variationId ?? 0))) item,
    ];
  }

  String _friendlyDioError(DioException e) {
    final payload = extractMap(e.response?.data);
    final errorMap = extractMap(payload['error']);

    final code = e.response?.statusCode ?? 0;
    final fallback = _fallbackForStatus(code);
    final apiMessage = (errorMap['message'] ?? payload['message'] ?? '')
        .toString()
        .trim();
    final safeApiMessage = _safeUserMessage(apiMessage);
    if (safeApiMessage != null) {
      return safeApiMessage;
    }

    return fallback;
  }

  String _fallbackForStatus(int code) {
    if (code >= 500) {
      return appL10n.aServerErrorOccurredPleaseTry2;
    }
    if (code == 422) {
      return appL10n.theInformationEnteredIsInvalidOr;
    }
    if (code == 401 || code == 403) {
      return appL10n.pleaseSignInAgain;
    }
    return appL10n.couldNotCompleteTheOrderPlease;
  }

  String? _safeUserMessage(String message) {
    final text = TextNormalizer.normalize(message).trim();
    if (text.isEmpty) {
      return null;
    }

    final lower = text.toLowerCase();
    const blockedTokens = <String>[
      'http://',
      'https://',
      'wp-json',
      'rest_route',
      'dioexception',
      'socketexception',
      'xmlhttprequest',
      '<html',
      '</html',
      'stacktrace',
    ];

    final hasTechnicalToken = blockedTokens.any(lower.contains);
    if (hasTechnicalToken) {
      return null;
    }

    // Ignore mojibake payloads caused by wrong server encoding.
    final looksBrokenEncoding = RegExp(
      r'[\u00D8\u00D9\u00C2\u00C3][A-Za-z0-9]',
    ).hasMatch(text);
    if (looksBrokenEncoding) {
      return null;
    }

    return text;
  }
}

/// The refused lines that are still in the cart.
final unavailableCartItemsProvider = Provider<List<CartItem>>((ref) {
  final refused = ref.watch(
    checkoutControllerProvider.select((s) => s.unavailableItems),
  );
  final items = ref.watch(cartControllerProvider).valueOrNull?.items;
  final keys = {for (final item in items ?? const <CartItem>[]) item.cartKey};
  return [
    for (final item in refused)
      if (keys.contains(item.cartKey)) item,
  ];
});

final checkoutControllerProvider =
    StateNotifierProvider<CheckoutNotifier, CheckoutState>((ref) {
      return CheckoutNotifier(ref);
    });
