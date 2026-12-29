import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/constants/endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/quick_offer_model.dart';
import '../models/quick_offers_api_response.dart';

final quickOffersRemoteDatasourceProvider =
    Provider<QuickOffersRemoteDatasource>((ref) {
      return QuickOffersRemoteDatasource(ref.watch(dioClientProvider));
    });

class QuickOffersResult {
  final List<QuickOfferModel> offers;
  final String version;
  final DateTime serverTime;
  final DateTime? nextRefreshAt;
  final int count;

  const QuickOffersResult({
    required this.offers,
    required this.version,
    required this.serverTime,
    this.nextRefreshAt,
    required this.count,
  });
}

class QuickOfferVersionResult {
  final String version;
  final DateTime serverTime;
  final DateTime? nextRefreshAt;
  final int count;

  const QuickOfferVersionResult({
    required this.version,
    required this.serverTime,
    this.nextRefreshAt,
    required this.count,
  });
}

class QuickOffersRemoteDatasource {
  final DioClient _client;

  QuickOffersRemoteDatasource(this._client);

  /// Fetch active offers + full meta as QuickOffersResult.
  Future<QuickOffersResult> fetchActiveQuickOffersResult({
    bool forceRefresh = false,
  }) async {
    final response = await _client.get(
      Endpoints.quickOffers(),
      queryParameters: _cacheBustQuery(forceRefresh),
      options: _getOptions(requiresAuth: false, forceRefresh: forceRefresh),
    );
    final apiResponse = QuickOffersApiResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'UNKNOWN',
        apiResponse.error?.message ?? 'Failed to fetch active quick offers',
      );
    }
    return QuickOffersResult(
      offers: apiResponse.offers ?? [],
      version: apiResponse.meta?.version ?? '',
      serverTime: _parseServerTime(apiResponse.meta?.serverTime),
      nextRefreshAt: _parseNullableServerTime(apiResponse.meta?.nextRefreshAt),
      count: apiResponse.meta?.count ?? 0,
    );
  }

  /// Fetch admin offers + full meta as QuickOffersResult.
  Future<QuickOffersResult> fetchAdminQuickOffersResult({
    bool forceRefresh = false,
  }) async {
    final response = await _client.get(
      Endpoints.quickOffersAdmin(),
      queryParameters: _cacheBustQuery(forceRefresh),
      options: _getOptions(requiresAuth: true, forceRefresh: forceRefresh),
    );
    final apiResponse = QuickOffersApiResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'UNKNOWN',
        apiResponse.error?.message ?? 'Failed to fetch admin quick offers',
      );
    }
    return QuickOffersResult(
      offers: apiResponse.offers ?? [],
      version: apiResponse.meta?.version ?? '',
      serverTime: _parseServerTime(apiResponse.meta?.serverTime),
      nextRefreshAt: _parseNullableServerTime(apiResponse.meta?.nextRefreshAt),
      count: apiResponse.meta?.count ?? 0,
    );
  }

  /// Lightweight version endpoint — does NOT load all offers.
  Future<QuickOfferVersionResult> fetchQuickOffersVersion({
    bool forceRefresh = false,
  }) async {
    final response = await _client.get(
      Endpoints.quickOffersVersion(),
      queryParameters: _cacheBustQuery(forceRefresh),
      options: _getOptions(requiresAuth: false, forceRefresh: forceRefresh),
    );
    final body = response.data as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>? ?? {};
    return QuickOfferVersionResult(
      version: (data['version'] ?? '').toString(),
      serverTime: _parseServerTime(data['server_time']),
      nextRefreshAt: _parseNullableServerTime(data['next_refresh_at']),
      count: _parseInt(data['count']),
    );
  }

  /// Legacy: fetch active offers as list only (for backward compat).
  Future<List<QuickOfferModel>> fetchActiveQuickOffers({
    bool forceRefresh = false,
  }) async {
    final result = await fetchActiveQuickOffersResult(
      forceRefresh: forceRefresh,
    );
    return result.offers;
  }

  /// Legacy: fetch admin offers as list only.
  Future<List<QuickOfferModel>> fetchAdminQuickOffers({
    bool forceRefresh = false,
  }) async {
    final result = await fetchAdminQuickOffersResult(
      forceRefresh: forceRefresh,
    );
    return result.offers;
  }

  Future<QuickOfferModel> createQuickOffer({
    required int productId,
    required String productName,
    required String productSku,
    required String imageUrl,
    required double regularPrice,
    required double salePrice,
    required String discountType,
    required double discountValue,
    required DateTime startsAt,
    required DateTime endsAt,
    int priority = 0,
    String stockScope = 'all',
    int? maxQuantityPerUser,
    String source = 'admin_app',
  }) async {
    final data = <String, dynamic>{
      'product_id': productId,
      'product_name': productName,
      'product_sku': productSku,
      'image_url': imageUrl,
      'regular_price': regularPrice,
      'sale_price': salePrice,
      'discount_type': discountType,
      'discount_value': discountValue,
      'starts_at': startsAt.toUtc().millisecondsSinceEpoch ~/ 1000,
      'ends_at': endsAt.toUtc().millisecondsSinceEpoch ~/ 1000,
      'priority': priority,
      'stock_scope': stockScope,
      'source': source,
    };
    if (maxQuantityPerUser != null) {
      data['max_quantity_per_user'] = maxQuantityPerUser;
    }

    try {
      final response = await _client.post(
        Endpoints.quickOffers(),
        data: data,
        options: Options(extra: const {'requiresAuth': true}),
      );
      final apiResponse = QuickOffersApiResponse.fromJson(
        response.data as Map<String, dynamic>,
      );
      if (!apiResponse.success) {
        throw QuickOfferApiException(
          apiResponse.error?.code ?? 'CREATE_FAILED',
          apiResponse.error?.message ?? 'Failed to create quick offer',
        );
      }
      return apiResponse.offer ??
          (throw QuickOfferApiException(
            'INVALID_RESPONSE',
            'Server did not return offer data',
          ));
    } on DioException catch (e) {
      final body = e.response?.data;
      if (body is Map<String, dynamic>) {
        final apiResponse = QuickOffersApiResponse.fromJson(body);
        if (apiResponse.error != null) {
          throw QuickOfferApiException(
            apiResponse.error!.code,
            apiResponse.error!.message,
          );
        }
      }
      rethrow;
    }
  }

  Future<QuickOfferModel> updateQuickOffer(
    int id, {
    double? regularPrice,
    double? salePrice,
    String? discountType,
    double? discountValue,
    DateTime? startsAt,
    DateTime? endsAt,
    int? priority,
    String? stockScope,
    int? maxQuantityPerUser,
  }) async {
    final data = <String, dynamic>{};
    if (regularPrice != null) data['regular_price'] = regularPrice;
    if (salePrice != null) data['sale_price'] = salePrice;
    if (discountType != null) data['discount_type'] = discountType;
    if (discountValue != null) data['discount_value'] = discountValue;
    if (startsAt != null) {
      data['starts_at'] = startsAt.toUtc().millisecondsSinceEpoch ~/ 1000;
    }
    if (endsAt != null) {
      data['ends_at'] = endsAt.toUtc().millisecondsSinceEpoch ~/ 1000;
    }
    if (priority != null) data['priority'] = priority;
    if (stockScope != null) data['stock_scope'] = stockScope;
    if (maxQuantityPerUser != null) {
      data['max_quantity_per_user'] = maxQuantityPerUser;
    }

    final response = await _client.put(
      Endpoints.quickOffer(id),
      data: data,
      options: Options(extra: const {'requiresAuth': true}),
    );
    final apiResponse = QuickOffersApiResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'UPDATE_FAILED',
        apiResponse.error?.message ?? 'Failed to update quick offer',
      );
    }
    return apiResponse.offer ??
        (throw QuickOfferApiException(
          'INVALID_RESPONSE',
          'Server did not return offer data',
        ));
  }

  Future<void> deleteQuickOffer(int id) async {
    final response = await _client.delete(
      Endpoints.quickOffer(id),
      options: Options(extra: const {'requiresAuth': true}),
    );
    final apiResponse = QuickOffersApiResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'DELETE_FAILED',
        apiResponse.error?.message ?? 'Failed to delete quick offer',
      );
    }
  }

  Future<void> activateQuickOffer(int id) async {
    final response = await _client.post(
      Endpoints.quickOfferActivate(id),
      options: Options(extra: const {'requiresAuth': true}),
    );
    final apiResponse = QuickOffersApiResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'ACTIVATE_FAILED',
        apiResponse.error?.message ?? 'Failed to activate quick offer',
      );
    }
  }

  Future<void> cancelQuickOffer(int id) async {
    final response = await _client.post(
      Endpoints.quickOfferCancel(id),
      options: Options(extra: const {'requiresAuth': true}),
    );
    final apiResponse = QuickOffersApiResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'CANCEL_FAILED',
        apiResponse.error?.message ?? 'Failed to cancel quick offer',
      );
    }
  }

  DateTime _parseServerTime(dynamic value) {
    final parsed = DateTime.tryParse((value ?? '').toString());
    return (parsed ?? DateTime.now().toUtc()).toUtc();
  }

  DateTime? _parseNullableServerTime(dynamic value) {
    final raw = (value ?? '').toString().trim();
    if (raw.isEmpty) {
      return null;
    }
    return DateTime.tryParse(raw)?.toUtc();
  }

  int _parseInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse((value ?? '').toString()) ?? 0;
  }

  Map<String, dynamic>? _cacheBustQuery(bool forceRefresh) {
    if (!forceRefresh) {
      return null;
    }
    return {'_ts': DateTime.now().millisecondsSinceEpoch};
  }

  Options _getOptions({
    required bool requiresAuth,
    required bool forceRefresh,
  }) {
    return Options(
      headers: forceRefresh
          ? const {'Cache-Control': 'no-cache', 'Pragma': 'no-cache'}
          : null,
      extra: {'requiresAuth': requiresAuth},
    );
  }
}

class QuickOfferApiException implements Exception {
  final String code;
  final String message;

  const QuickOfferApiException(this.code, this.message);

  @override
  String toString() => 'QuickOfferApiException($code): $message';
}
