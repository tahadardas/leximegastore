import '../../../../core/utils/safe_parsers.dart';

class QuickOfferModel {
  final int id;
  final int productId;
  final String productName;
  final String productSku;
  final String imageUrl;
  final double regularPrice;
  final double salePrice;
  final String discountType;
  final double discountValue;
  final DateTime startsAt;
  final DateTime endsAt;
  final bool isActive;
  final String status;
  final int priority;
  final String stockScope;
  final int? maxQuantityPerUser;
  final int createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String source;

  const QuickOfferModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productSku,
    required this.imageUrl,
    required this.regularPrice,
    required this.salePrice,
    required this.discountType,
    required this.discountValue,
    required this.startsAt,
    required this.endsAt,
    required this.isActive,
    required this.status,
    required this.priority,
    required this.stockScope,
    this.maxQuantityPerUser,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.source,
  });

  static const _allowedStatuses = ['draft', 'active', 'expired', 'cancelled'];

  static const _allowedDiscountTypes = ['fixed', 'percentage'];

  /// Strict factory: throws [QuickOfferValidationException] on invalid data.
  factory QuickOfferModel.fromJson(Map<String, dynamic> json) {
    final id = parseInt(json['id']);
    final productId = parseInt(json['product_id']);
    final regularPrice = parseDouble(json['regular_price']);
    final salePrice = parseDouble(json['sale_price']);
    final startsAt = _parseDateTimeStrict(json['starts_at']);
    final endsAt = _parseDateTimeStrict(json['ends_at']);
    final createdAt = _parseDateTimeOptional(json['created_at']) ?? startsAt;
    final updatedAt = _parseDateTimeOptional(json['updated_at']) ?? createdAt;
    final status = (json['status'] ?? '').toString().trim();
    final discountType = (json['discount_type'] ?? '').toString().trim();
    final stockScope = _normalizeStockScope(json['stock_scope']);

    if (id <= 0) {
      throw QuickOfferValidationException('id', 'Invalid or missing id: $id');
    }
    if (productId <= 0) {
      throw QuickOfferValidationException(
        'productId',
        'Invalid or missing product_id: $productId',
      );
    }
    if (regularPrice <= 0) {
      throw QuickOfferValidationException(
        'regularPrice',
        'regular_price must be > 0, got $regularPrice',
      );
    }
    if (salePrice <= 0) {
      throw QuickOfferValidationException(
        'salePrice',
        'sale_price must be > 0, got $salePrice',
      );
    }
    if (salePrice >= regularPrice) {
      throw QuickOfferValidationException(
        'salePrice',
        'sale_price ($salePrice) must be < regular_price ($regularPrice)',
      );
    }
    if (!startsAt.isBefore(endsAt)) {
      throw QuickOfferValidationException(
        'dates',
        'starts_at ($startsAt) must be before ends_at ($endsAt)',
      );
    }
    if (!_allowedStatuses.contains(status)) {
      throw QuickOfferValidationException(
        'status',
        'Invalid status "$status". Allowed: ${_allowedStatuses.join(', ')}',
      );
    }
    if (!_allowedDiscountTypes.contains(discountType)) {
      throw QuickOfferValidationException(
        'discountType',
        'Invalid discount_type "$discountType". Allowed: ${_allowedDiscountTypes.join(', ')}',
      );
    }

    return QuickOfferModel(
      id: id,
      productId: productId,
      productName: (json['product_name'] ?? '').toString(),
      productSku: (json['product_sku'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      regularPrice: regularPrice,
      salePrice: salePrice,
      discountType: discountType,
      discountValue: parseDouble(json['discount_value']),
      startsAt: startsAt,
      endsAt: endsAt,
      isActive: parseBool(json['is_active']),
      status: status,
      priority: parseInt(json['priority']),
      stockScope: stockScope,
      maxQuantityPerUser: parseIntNullable(json['max_quantity_per_user']),
      createdBy: parseInt(json['created_by']),
      createdAt: createdAt,
      updatedAt: updatedAt,
      source: (json['source'] ?? 'admin_app').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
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
    'is_active': isActive,
    'status': status,
    'priority': priority,
    'stock_scope': stockScope,
    'max_quantity_per_user': maxQuantityPerUser,
    'created_by': createdBy,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'source': source,
  };

  QuickOfferModel copyWith({
    int? id,
    int? productId,
    String? productName,
    String? productSku,
    String? imageUrl,
    double? regularPrice,
    double? salePrice,
    String? discountType,
    double? discountValue,
    DateTime? startsAt,
    DateTime? endsAt,
    bool? isActive,
    String? status,
    int? priority,
    String? stockScope,
    int? maxQuantityPerUser,
    int? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? source,
  }) {
    return QuickOfferModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productSku: productSku ?? this.productSku,
      imageUrl: imageUrl ?? this.imageUrl,
      regularPrice: regularPrice ?? this.regularPrice,
      salePrice: salePrice ?? this.salePrice,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      stockScope: stockScope ?? this.stockScope,
      maxQuantityPerUser: maxQuantityPerUser ?? this.maxQuantityPerUser,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
    );
  }

  double get discountPercent {
    if (regularPrice <= 0) return 0;
    return _round2((regularPrice - salePrice) / regularPrice * 100);
  }

  double get discountAmount {
    if (regularPrice <= 0 || salePrice <= 0 || salePrice >= regularPrice) {
      return 0;
    }
    return _round2(regularPrice - salePrice);
  }

  bool get hasConsistentDiscount {
    if (discountValue <= 0) return false;
    final expected = discountType == 'percentage'
        ? discountPercent
        : discountAmount;
    return (_round2(discountValue) - expected).abs() <= 0.02;
  }

  bool get isCurrentlyActive {
    if (!isActive || status != 'active') return false;
    final now = DateTime.now().toUtc();
    if (now.isBefore(startsAt) || now.isAfter(endsAt)) return false;
    return true;
  }

  /// Strict parsing: throws on invalid/missing values.
  /// Never returns DateTime.now() as fallback.
  static DateTime _parseDateTimeStrict(dynamic value) {
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value * 1000, isUtc: true);
    }
    if (value is String) {
      final trimmed = value.trim();
      final mysqlUtc = RegExp(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$');
      if (mysqlUtc.hasMatch(trimmed)) {
        final parsed = DateTime.tryParse('${trimmed.replaceFirst(' ', 'T')}Z');
        if (parsed != null) return parsed.toUtc();
      }
      final parsed = DateTime.tryParse(trimmed);
      if (parsed != null) return parsed.toUtc();
      final ts = int.tryParse(trimmed);
      if (ts != null) {
        return DateTime.fromMillisecondsSinceEpoch(ts * 1000, isUtc: true);
      }
    }
    throw QuickOfferValidationException(
      'date',
      'Cannot parse datetime: $value (type: ${value?.runtimeType})',
    );
  }

  static DateTime? _parseDateTimeOptional(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return null;
    try {
      return _parseDateTimeStrict(value);
    } on QuickOfferValidationException {
      return null;
    }
  }

  static String _normalizeStockScope(dynamic value) {
    final scope = (value ?? 'all').toString().trim();
    return scope == 'in_stock_only' ? scope : 'all';
  }

  static double _round2(double value) => (value * 100).roundToDouble() / 100;
}

class QuickOfferValidationException implements Exception {
  final String field;
  final String message;

  const QuickOfferValidationException(this.field, this.message);

  @override
  String toString() => 'QuickOfferValidationException($field): $message';
}
