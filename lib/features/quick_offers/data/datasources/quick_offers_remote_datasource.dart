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

class QuickOffersRemoteDatasource {
  final DioClient _client;

  QuickOffersRemoteDatasource(this._client);

  Future<List<QuickOfferModel>> fetchActiveQuickOffers() async {
    final response = await _client.get(
      Endpoints.quickOffers(),
      options: Options(extra: const {'requiresAuth': false}),
    );
    final apiResponse =
        QuickOffersApiResponse.fromJson(response.data as Map<String, dynamic>);
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'UNKNOWN',
        apiResponse.error?.message ?? 'Failed to fetch active quick offers',
      );
    }
    return apiResponse.offers ?? [];
  }

  Future<List<QuickOfferModel>> fetchAdminQuickOffers() async {
    final response = await _client.get(Endpoints.quickOffersAdmin());
    final apiResponse =
        QuickOffersApiResponse.fromJson(response.data as Map<String, dynamic>);
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'UNKNOWN',
        apiResponse.error?.message ?? 'Failed to fetch admin quick offers',
      );
    }
    return apiResponse.offers ?? [];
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
    final response = await _client.post(
      Endpoints.quickOffers(),
      data: {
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
        'max_quantity_per_user': maxQuantityPerUser,
        'source': source,
      },
    );
    final apiResponse =
        QuickOffersApiResponse.fromJson(response.data as Map<String, dynamic>);
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'CREATE_FAILED',
        apiResponse.error?.message ?? 'Failed to create quick offer',
      );
    }
    return apiResponse.offer ??
        (throw QuickOfferApiException(
            'INVALID_RESPONSE', 'Server did not return offer data'));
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
    );
    final apiResponse =
        QuickOffersApiResponse.fromJson(response.data as Map<String, dynamic>);
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'UPDATE_FAILED',
        apiResponse.error?.message ?? 'Failed to update quick offer',
      );
    }
    return apiResponse.offer ??
        (throw QuickOfferApiException(
            'INVALID_RESPONSE', 'Server did not return offer data'));
  }

  Future<void> deleteQuickOffer(int id) async {
    final response = await _client.delete(Endpoints.quickOffer(id));
    final apiResponse =
        QuickOffersApiResponse.fromJson(response.data as Map<String, dynamic>);
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'DELETE_FAILED',
        apiResponse.error?.message ?? 'Failed to delete quick offer',
      );
    }
  }

  Future<void> activateQuickOffer(int id) async {
    final response = await _client.post(Endpoints.quickOfferActivate(id));
    final apiResponse =
        QuickOffersApiResponse.fromJson(response.data as Map<String, dynamic>);
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'ACTIVATE_FAILED',
        apiResponse.error?.message ?? 'Failed to activate quick offer',
      );
    }
  }

  Future<void> cancelQuickOffer(int id) async {
    final response = await _client.post(Endpoints.quickOfferCancel(id));
    final apiResponse =
        QuickOffersApiResponse.fromJson(response.data as Map<String, dynamic>);
    if (!apiResponse.success) {
      throw QuickOfferApiException(
        apiResponse.error?.code ?? 'CANCEL_FAILED',
        apiResponse.error?.message ?? 'Failed to cancel quick offer',
      );
    }
  }
}

class QuickOfferApiException implements Exception {
  final String code;
  final String message;

  const QuickOfferApiException(this.code, this.message);

  @override
  String toString() => 'QuickOfferApiException($code): $message';
}
