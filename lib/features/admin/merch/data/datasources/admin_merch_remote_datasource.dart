import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../config/constants/endpoints.dart';
import '../../../../../core/network/dio_client.dart';
import '../../domain/entities/admin_ad_banner.dart';
import '../../domain/entities/admin_home_section.dart';
import '../../domain/entities/admin_merch_category.dart';
import '../../domain/entities/admin_merch_product.dart';
import '../../domain/entities/admin_review.dart';

final adminMerchRemoteDatasourceProvider = Provider<AdminMerchRemoteDatasource>(
  (ref) {
    return AdminMerchRemoteDatasource(ref.watch(dioClientProvider));
  },
);

class AdminMerchRemoteDatasource {
  final DioClient _client;

  AdminMerchRemoteDatasource(this._client);

  Future<List<AdminMerchCategory>> getCategories() async {
    final response = await _client.get(Endpoints.adminMerchCategories());
    final data = extractMap(response.data);
    final rows = extractList(data['items']);
    return rows
        .whereType<Map>()
        .map(
          (row) => AdminMerchCategory.fromJson(Map<String, dynamic>.from(row)),
        )
        .toList();
  }

  Future<void> saveCategoriesOrder(List<AdminMerchCategory> items) async {
    await _client.patch(
      Endpoints.adminMerchCategories(),
      data: {'items': items.map((item) => item.toOrderJson()).toList()},
    );
  }

  Future<List<AdminMerchProduct>> getCategoryProducts({
    required int termId,
    String search = '',
    int page = 1,
    int perPage = 200,
  }) async {
    final response = await _client.get(
      Endpoints.adminMerchCategoryProducts(),
      queryParameters: {
        'term_id': termId,
        'search': search,
        'page': page,
        'per_page': perPage,
      },
    );

    final data = extractMap(response.data);
    final rows = extractList(data['items']);
    return rows
        .whereType<Map>()
        .map(
          (row) => AdminMerchProduct.fromJson(Map<String, dynamic>.from(row)),
        )
        .toList();
  }

  Future<void> saveCategoryProducts({
    required int termId,
    required List<AdminMerchProduct> items,
    bool replaceAll = false,
  }) async {
    await _client.patch(
      Endpoints.adminMerchCategoryProductsBulk(),
      data: {
        'term_id': termId,
        'replace_all': replaceAll,
        'items': List.generate(
          items.length,
          (index) => items[index].toPatchJson(index + 1),
        ),
      },
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  Future<List<AdminHomeSection>> getHomeSections() async {
    final response = await _client.get(Endpoints.adminMerchHomeSections());
    final data = extractMap(response.data);
    final rows = extractList(data['items']);

    return rows
        .whereType<Map>()
        .map((row) => AdminHomeSection.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<void> createHomeSection({
    required String titleAr,
    required String type,
    int? termId,
    bool isActive = true,
    String subtitleAr = '',
    String layout = '',
    bool showViewAll = false,
    String viewAllUrl = '',
    String icon = '',
    String backgroundColor = '',
    String accentColor = '',
  }) async {
    final data = <String, dynamic>{
      'title_ar': titleAr,
      'type': type,
      'is_active': isActive,
      'show_view_all': showViewAll,
      'layout': layout,
    };
    if (termId != null) data['term_id'] = termId;
    if (subtitleAr.trim().isNotEmpty) data['subtitle_ar'] = subtitleAr.trim();
    if (viewAllUrl.trim().isNotEmpty) data['view_all_url'] = viewAllUrl.trim();
    if (icon.trim().isNotEmpty) data['icon'] = icon.trim();
    if (backgroundColor.trim().isNotEmpty) {
      data['background_color'] = backgroundColor.trim();
    }
    if (accentColor.trim().isNotEmpty) {
      data['accent_color'] = accentColor.trim();
    }

    await _client.post(Endpoints.adminMerchHomeSections(), data: data);
  }

  Future<void> updateHomeSection(
    int id, {
    String? titleAr,
    String? type,
    int? termId,
    bool? isActive,
    int? sortOrder,
    String? subtitleAr,
    String? layout,
    bool? showViewAll,
    String? viewAllUrl,
    String? icon,
    String? backgroundColor,
    String? accentColor,
  }) async {
    final data = <String, dynamic>{};
    if (titleAr != null) data['title_ar'] = titleAr;
    if (type != null) data['type'] = type;
    if (termId != null) data['term_id'] = termId;
    if (isActive != null) data['is_active'] = isActive;
    if (sortOrder != null) data['sort_order'] = sortOrder;
    if (subtitleAr != null) data['subtitle_ar'] = subtitleAr;
    if (layout != null) data['layout'] = layout;
    if (showViewAll != null) data['show_view_all'] = showViewAll;
    if (viewAllUrl != null) data['view_all_url'] = viewAllUrl;
    if (icon != null) data['icon'] = icon;
    if (backgroundColor != null) data['background_color'] = backgroundColor;
    if (accentColor != null) data['accent_color'] = accentColor;

    await _client.patch(Endpoints.adminMerchHomeSection(id), data: data);
  }

  Future<void> deleteHomeSection(int id) async {
    await _client.delete(Endpoints.adminMerchHomeSection(id));
  }

  Future<void> reorderHomeSections(List<AdminHomeSection> items) async {
    await _client.patch(
      Endpoints.adminMerchHomeSectionsReorder(),
      data: {
        'items': List.generate(
          items.length,
          (index) => {'id': items[index].id, 'sort_order': index + 1},
        ),
      },
    );
  }

  Future<List<AdminMerchProduct>> getHomeSectionItems(int sectionId) async {
    final response = await _client.get(
      Endpoints.adminMerchHomeSectionItems(sectionId),
    );
    final data = extractMap(response.data);
    final rows = extractList(data['items']);

    return rows
        .whereType<Map>()
        .map(
          (row) => AdminMerchProduct.fromJson(Map<String, dynamic>.from(row)),
        )
        .toList();
  }

  Future<void> saveHomeSectionItems({
    required int sectionId,
    required List<AdminMerchProduct> items,
  }) async {
    final payload = {
      'items': List.generate(
        items.length,
        (index) => items[index].toPatchJson(index + 1),
      ),
    };

    try {
      await _client.patch(
        Endpoints.adminMerchHomeSectionItems(sectionId),
        data: payload,
      );
    } on DioException {
      // Some hosts/proxies are stricter with PATCH. Route accepts EDITABLE,
      // so POST is a safe fallback.
      await _client.post(
        Endpoints.adminMerchHomeSectionItems(sectionId),
        data: payload,
      );
    }
  }

  Future<List<AdminAdBanner>> getAdBanners() async {
    final response = await _client.get(Endpoints.adminMerchAdBanners());
    final data = extractMap(response.data);
    final rows = extractList(data['items']);
    return rows
        .whereType<Map>()
        .map((row) => AdminAdBanner.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<void> saveAdBanners(List<AdminAdBanner> items) async {
    final payload = {
      'items': List.generate(
        items.length,
        (index) => items[index].toJson(index + 1),
      ),
    };

    try {
      await _client.patch(Endpoints.adminMerchAdBanners(), data: payload);
    } on DioException {
      // Some hosts/proxies are stricter with PATCH. Route accepts EDITABLE,
      // so POST is a safe fallback.
      await _client.post(Endpoints.adminMerchAdBanners(), data: payload);
    }
  }

  Future<List<AdminMerchProduct>> getFlashDeals() async {
    final response = await _client.get(Endpoints.adminMerchDeals());
    final data = extractMap(response.data);
    final rows = extractList(data['items']);
    return rows
        .whereType<Map>()
        .map(
          (row) => AdminMerchProduct.fromJson(Map<String, dynamic>.from(row)),
        )
        .toList();
  }

  Future<void> scheduleFlashDeal({
    required int productId,
    required double salePrice,
    required DateTime startsAt,
    required DateTime endsAt,
  }) async {
    await _client.post(
      Endpoints.adminMerchDealsSchedule(),
      data: {
        'product_id': productId,
        'sale_price': salePrice,
        // Convert to UTC explicitly and output Unix seconds timestamp
        'date_from': startsAt.toUtc().millisecondsSinceEpoch ~/ 1000,
        'date_to': endsAt.toUtc().millisecondsSinceEpoch ~/ 1000,
      },
    );
  }

  Future<void> deleteFlashDeal(int productId) async {
    await _client.delete(Endpoints.adminMerchDeal(productId));
  }

  Future<List<AdminReview>> getReviews({
    required String status,
    int page = 1,
    int perPage = 50,
  }) async {
    final response = await _client.get(
      Endpoints.adminMerchReviews(),
      queryParameters: {'status': status, 'page': page, 'per_page': perPage},
    );

    final data = extractMap(response.data);
    final rows = extractList(data['items']);
    return rows
        .whereType<Map>()
        .map((row) => AdminReview.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<void> updateReviewStatus({
    required int id,
    required String status,
  }) async {
    await _client.patch(
      Endpoints.adminMerchReview(id),
      data: {'status': status},
    );
  }
}
