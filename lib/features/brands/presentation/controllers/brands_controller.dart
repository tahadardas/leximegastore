import '../../../../core/localization/content_language.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/brand_entity.dart';
import '../../data/repositories/brands_repository_impl.dart';

final brandsControllerProvider =
    AutoDisposeAsyncNotifierProvider<BrandsController, List<BrandEntity>>(
      BrandsController.new,
    );

class BrandsController extends AutoDisposeAsyncNotifier<List<BrandEntity>> {
  @override
  Future<List<BrandEntity>> build() async {
    ref.watch(contentLanguageProvider);
    return _fetchBrands(forceRefresh: false);
  }

  Future<List<BrandEntity>> _fetchBrands({required bool forceRefresh}) async {
    final repo = ref.read(brandsRepositoryProvider);

    try {
      final list = await repo.getBrands(forceRefresh: forceRefresh);

      final filtered = list
          .where((brand) => brand.isActive && brand.name.trim().isNotEmpty)
          .toList();

      filtered.sort((a, b) {
        if (a.sortOrder != b.sortOrder) {
          return a.sortOrder.compareTo(b.sortOrder);
        }
        return a.name.compareTo(b.name);
      });

      return filtered;
    } catch (e) {
      // Return empty or throw based on preference.
      // For public homepage rails, throwing allows AsyncValue to represent errors properly.
      rethrow;
    }
  }

  Future<void> refresh() async {
    final ctx = ContentLanguage.capture();
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _fetchBrands(forceRefresh: true),
    );
    if (!ctx.isCurrent) return;
    state = result;
  }

  Future<void> refreshSilently({bool forceRefresh = false}) async {
    final ctx = ContentLanguage.capture();
    final previous = state.valueOrNull;
    final result = await AsyncValue.guard(
      () => _fetchBrands(forceRefresh: forceRefresh),
    );
    if (!ctx.isCurrent) return;
    final value = result.valueOrNull;
    if (value != null) {
      state = AsyncData(value);
      return;
    }
    if (previous == null) {
      state = result;
    }
  }
}
