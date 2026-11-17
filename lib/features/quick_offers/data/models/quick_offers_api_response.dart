import 'quick_offer_model.dart';

class QuickOffersApiResponse {
  final bool success;
  final List<QuickOfferModel>? offers;
  final QuickOfferModel? offer;
  final int? offerId;
  final String? message;
  final QuickOffersMeta? meta;
  final QuickOfferError? error;

  const QuickOffersApiResponse({
    required this.success,
    this.offers,
    this.offer,
    this.offerId,
    this.message,
    this.meta,
    this.error,
  });

  factory QuickOffersApiResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final Map<String, dynamic>? dataMap = data is Map<String, dynamic>
        ? data
        : null;

    List<QuickOfferModel>? parseOffers() {
      final raw = dataMap?['offers'];
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map((e) => QuickOfferModel.fromJson(e))
            .toList();
      }
      return null;
    }

    QuickOfferModel? parseOffer() {
      final raw = dataMap?['offer'];
      if (raw is Map<String, dynamic>) return QuickOfferModel.fromJson(raw);
      return null;
    }

    QuickOffersMeta? parseMeta() {
      final raw = json['meta'];
      if (raw is Map<String, dynamic>) return QuickOffersMeta.fromJson(raw);
      return null;
    }

    QuickOfferError? parseError() {
      final raw = json['error'];
      if (raw is Map<String, dynamic>) return QuickOfferError.fromJson(raw);
      return null;
    }

    return QuickOffersApiResponse(
      success: json['success'] == true,
      offers: parseOffers(),
      offer: parseOffer(),
      offerId: _parseIntNullable(dataMap?['offer_id']),
      message: dataMap?['message'] as String?,
      meta: parseMeta(),
      error: parseError(),
    );
  }

  static int? _parseIntNullable(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}

class QuickOffersMeta {
  final String serverTime;
  final String serverTimezone;
  final String version;
  final String nextRefreshAt;
  final int count;

  const QuickOffersMeta({
    required this.serverTime,
    required this.serverTimezone,
    required this.version,
    required this.nextRefreshAt,
    required this.count,
  });

  factory QuickOffersMeta.fromJson(Map<String, dynamic> json) {
    return QuickOffersMeta(
      serverTime: (json['server_time'] ?? '').toString(),
      serverTimezone: (json['server_timezone'] ?? '').toString(),
      version: (json['version'] ?? '').toString(),
      nextRefreshAt: (json['next_refresh_at'] ?? '').toString(),
      count: QuickOffersApiResponse._parseIntNullable(json['count']) ?? 0,
    );
  }
}

class QuickOfferError {
  final String code;
  final String message;

  const QuickOfferError({required this.code, required this.message});

  factory QuickOfferError.fromJson(Map<String, dynamic> json) {
    return QuickOfferError(
      code: (json['code'] ?? 'UNKNOWN').toString(),
      message: (json['message'] ?? '').toString(),
    );
  }
}
