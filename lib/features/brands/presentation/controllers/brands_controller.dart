import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/brand_entity.dart';
import '../../data/repositories/brands_repository_impl.dart';

final brandsControllerProvider =
    AutoDisposeAsyncNotifierProvider<BrandsController, List<BrandEntity>>(
      BrandsController.new,
    );

class BrandsController extends AutoDisposeAsyncNotifier<List<BrandEntity>> {
  int _currentVersion = -1;

  int get currentVersion => _currentVersion;

  @override
  Future<List<BrandEntity>> build() async {
    return _fetchBrands(forceRefresh: false);
  }

  Future<List<BrandEntity>> _fetchBrands({required bool forceRefresh}) async {
    final repo = ref.read(brandsRepositoryProvider);

    try {
      final latestVersion = await repo.getBrandsVersion();

      if (!forceRefresh && _currentVersion == latestVersion && state.hasValue) {
        return state.value!;
      }

      final list = await repo.getBrands(forceRefresh: forceRefresh);
      _currentVersion = latestVersion;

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
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchBrands(forceRefresh: true));
  }

  Future<void> refreshSilently({bool forceRefresh = false}) async {
    final previous = state.valueOrNull;
    final result = await AsyncValue.guard(
      () => _fetchBrands(forceRefresh: forceRefresh),
    );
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
